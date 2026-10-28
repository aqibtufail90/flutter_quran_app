import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/layout.dart';
import '../../core/navigation.dart';
import '../../core/quran_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/quran_models.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final text = Theme.of(context).textTheme;
    final pad = AppLayout.pagePadding(context);

    return ContentWidth(
      child: ListenableBuilder(
        listenable: app.bookmarks,
        builder: (context, _) {
          final items = <Ayah>[
            for (final ref in app.bookmarks.all)
              if (app.repository.ayah(ref) case final ayah?) ayah,
          ];

          if (items.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, AppSpacing.xl, pad, 0),
                  child: Text('Bookmarks', style: text.headlineMedium),
                ),
                const Expanded(
                  child: EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'No Bookmarks Yet',
                    message:
                        'Save your favorite Ayahs while reading the Quran.',
                  ),
                ),
              ],
            );
          }

          return ListView.builder(
            key: const PageStorageKey('bookmarks'),
            padding: EdgeInsets.fromLTRB(pad, AppSpacing.xl, pad, AppSpacing.xxl),
            itemCount: items.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bookmarks', style: text.headlineMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${items.length} saved ${items.length == 1 ? 'Ayah' : 'Ayahs'}',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                );
              }
              final ayah = items[i - 1];
              final tile = _BookmarkTile(
                key: ValueKey(ayah.ref.key),
                ayah: ayah,
              );
              return i <= 8
                  ? FadeSlideIn(
                      key: ValueKey('enter-${ayah.ref.key}'),
                      delay: Duration(milliseconds: 40 * i),
                      child: tile,
                    )
                  : tile;
            },
          );
        },
      ),
    );
  }
}

class _BookmarkTile extends StatefulWidget {
  const _BookmarkTile({super.key, required this.ayah});

  final Ayah ayah;

  @override
  State<_BookmarkTile> createState() => _BookmarkTileState();
}

class _BookmarkTileState extends State<_BookmarkTile>
    with SingleTickerProviderStateMixin {
  // 1 = fully shown. Reversed to 0 to collapse the tile before removal.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  bool _removing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    if (_removing) return;
    _removing = true;
    final bookmarks = context.app.bookmarks;
    await _controller.reverse();
    await bookmarks.remove(widget.ayah.ref);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final text = Theme.of(context).textTheme;
    final ayah = widget.ayah;
    final surah = app.repository.surah(ayah.surah);

    return FadeTransition(
      opacity: _curve,
      child: SizeTransition(
        sizeFactor: _curve,
        axisAlignment: -1,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Dismissible(
            key: ValueKey('dismiss-${ayah.ref.key}'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => app.bookmarks.remove(ayah.ref),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Icon(Icons.bookmark_remove_outlined,
                  color: AppColors.textSecondary),
            ),
            child: PressableCard(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.lg,
              ),
              onTap: () =>
                  openReader(context, surah: ayah.surah, ayah: ayah.number),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${surah.name} · ${ayah.surah}:${ayah.number}',
                          style: text.labelLarge?.copyWith(
                            fontSize: 13,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove bookmark',
                        visualDensity: VisualDensity.compact,
                        onPressed: _remove,
                        icon: const Icon(Icons.bookmark_rounded,
                            color: AppColors.gold),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: Text(
                      ayah.arabic,
                      textDirection: TextDirection.rtl,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: QuranText.arabic(24, height: 1.9),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: Text(
                      ayah.translation,
                      style: text.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
