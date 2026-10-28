import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/navigation.dart';
import '../../../core/quran_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bookmark_button.dart';
import '../../../core/widgets/motion.dart';

class DailyVerseCard extends StatelessWidget {
  const DailyVerseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.app.repository;
    final verse = repo.verseOfTheDay(DateTime.now());
    final surah = repo.surah(verse.surah);
    final text = Theme.of(context).textTheme;

    return PressableCard(
      color: AppColors.goldPale,
      borderColor: AppColors.goldLight,
      radius: AppRadius.lg,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      onTap: () => openReader(context, surah: verse.surah, ayah: verse.number),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_twilight_rounded,
                  size: 18, color: AppColors.gold),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'VERSE OF THE DAY',
                  style: text.labelLarge?.copyWith(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              BookmarkButton(ayah: verse.ref),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  verse.arabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: QuranText.arabic(28),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  verse.translation,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${surah.name} · ${verse.surah}:${verse.number}',
                  textAlign: TextAlign.center,
                  style: text.labelLarge?.copyWith(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
