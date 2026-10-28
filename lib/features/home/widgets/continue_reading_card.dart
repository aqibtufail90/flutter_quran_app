import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/navigation.dart';
import '../../../core/quran_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/quran_models.dart';

class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return ListenableBuilder(
      listenable: app.reading,
      builder: (context, _) {
        final position = app.reading.position;
        if (position == null) return const _StartCard();
        return _ResumeCard(
          surah: app.repository.surah(position.surah),
          ayah: position.ayah,
        );
      },
    );
  }
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.surah, required this.ayah});

  final Surah surah;
  final int ayah;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final progress = (ayah / surah.ayahCount).clamp(0.0, 1.0);
    final soft = AppColors.onPrimary.withValues(alpha: 0.78);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'CONTINUE READING',
                  style: text.labelLarge?.copyWith(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    color: AppColors.goldLight,
                  ),
                ),
              ),
              Text(
                surah.arabicName,
                textDirection: TextDirection.rtl,
                style: QuranText.arabic(26,
                    color: AppColors.onPrimary, height: 1.4),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            surah.name,
            style: text.headlineMedium?.copyWith(color: AppColors.onPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Surah ${surah.number} · Ayah $ayah of ${surah.ayahCount}',
            style: text.bodyMedium?.copyWith(color: soft),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: AppDurations.slow,
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      color: AppColors.goldLight,
                      backgroundColor:
                          AppColors.onPrimary.withValues(alpha: 0.22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '${(progress * 100).round()}%',
                style: text.labelLarge?.copyWith(
                  fontSize: 13,
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () =>
                openReader(context, surah: surah.number, ayah: ayah),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Continue Reading'),
          ),
        ],
      ),
    );
  }
}

/// Shown until the user has read something — no fake progress.
class _StartCard extends StatelessWidget {
  const _StartCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.goldPale,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(Icons.menu_book_rounded,
                    color: AppColors.gold),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text('Begin your reading', style: text.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Your place is saved automatically, so you can return to it here at any time.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () => openReader(context, surah: 1),
            child: const Text('Start with Al-Fatihah'),
          ),
        ],
      ),
    );
  }
}
