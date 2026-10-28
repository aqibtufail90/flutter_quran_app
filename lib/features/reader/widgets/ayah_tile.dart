import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/quran_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bookmark_button.dart';
import '../../../data/models/quran_models.dart';

/// One ayah: Arabic first, translation beneath, quiet actions on the top row.
class AyahTile extends StatefulWidget {
  const AyahTile({
    super.key,
    required this.ayah,
    required this.arabicSize,
    required this.showTranslation,
    required this.showBadge,
    this.highlight = false,
  });

  final Ayah ayah;
  final double arabicSize;
  final bool showTranslation;
  final bool showBadge;

  /// Briefly tints the ayah so the reader can see where they landed.
  final bool highlight;

  @override
  State<AyahTile> createState() => _AyahTileState();
}

class _AyahTileState extends State<AyahTile> {
  bool _lit = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.highlight) {
      _lit = true;
      _timer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) setState(() => _lit = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ayah = widget.ayah;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: AppDurations.slow,
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            0,
            AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: _lit ? AppColors.goldPale : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (widget.showBadge)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${ayah.surah}:${ayah.number}',
                        style: text.labelLarge?.copyWith(
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  const Spacer(),
                  BookmarkButton(ayah: ayah.ref),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Text(
                  ayah.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.start, // = right edge under RTL
                  style: QuranText.arabic(widget.arabicSize),
                ),
              ),
              if (widget.showTranslation) ...[
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: Text(ayah.translation, style: text.bodyLarge),
                ),
              ],
            ],
          ),
        ),
        const Divider(),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
