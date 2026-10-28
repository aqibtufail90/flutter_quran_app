import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../app/app_scope.dart';
import '../../core/layout.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/quran_models.dart';
import 'widgets/ayah_tile.dart';
import 'widgets/surah_header.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialAyah = 1,
  });

  final int surahNumber;
  final int initialAyah;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _positions = ItemPositionsListener.create();
  late final AppServices _app;
  late final Surah _surah;
  late final List<Ayah> _ayahs;

  @override
  void initState() {
    super.initState();
    _app = AppScope.of(context);
    _surah = _app.repository.surah(widget.surahNumber);
    _ayahs = _app.repository.ayahsOf(widget.surahNumber);
    _positions.itemPositions.addListener(_onPositionsChanged);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onPositionsChanged);
    super.dispose();
  }

  /// Item 0 is the surah header; item N (N >= 1) is ayah N.
  void _onPositionsChanged() {
    if (_ayahs.isEmpty) return; // never record progress for unreadable surahs
    final visible = _positions.itemPositions.value
        .where((p) => p.itemTrailingEdge > 0.05);
    if (visible.isEmpty) return;
    final first = visible.map((p) => p.index).reduce((a, b) => a < b ? a : b);
    _app.reading.update(
      AyahRef(_surah.number, first.clamp(1, _ayahs.length).toInt()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pad = AppLayout.pagePadding(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final startIndex = widget.initialAyah > 1 ? widget.initialAyah : 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(_surah.name, style: text.titleMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Center(
              child: Text(
                '${_surah.number}/114',
                style: text.bodyMedium?.copyWith(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: ListenableBuilder(
          listenable: _app.settings,
          builder: (context, _) {
            final settings = _app.settings;
            return ScrollablePositionedList.builder(
              initialScrollIndex: startIndex,
              itemPositionsListener: _positions,
              padding: EdgeInsets.fromLTRB(
                pad,
                AppSpacing.md,
                pad,
                AppSpacing.xxxl + bottomInset,
              ),
              itemCount: 1 + (_ayahs.isEmpty ? 1 : _ayahs.length),
              itemBuilder: (context, index) {
                if (index == 0) return SurahHeader(surah: _surah);
                if (_ayahs.isEmpty) return const _UnavailableNotice();
                final ayah = _ayahs[index - 1];
                return AyahTile(
                  key: ValueKey(ayah.ref.key),
                  ayah: ayah,
                  arabicSize: settings.arabicSize,
                  showTranslation: settings.showTranslation,
                  showBadge: settings.showAyahBadges,
                  highlight:
                      widget.initialAyah > 1 && ayah.number == widget.initialAyah,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Shown while only a subset of the Quran text is bundled. Disappears on its
/// own once a full-text QuranRepository is connected.
class _UnavailableNotice extends StatelessWidget {
  const _UnavailableNotice();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: AppColors.gold),
          const SizedBox(height: AppSpacing.md),
          Text('Not available yet',
              style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'The text of this surah isn\'t on this device yet.',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
