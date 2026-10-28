import 'package:flutter/material.dart';

import '../../../core/quran_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/quran_models.dart';
import '../../../data/quran_constants.dart';

class SurahHeader extends StatelessWidget {
  const SurahHeader({super.key, required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            surah.arabicName,
            textDirection: TextDirection.rtl,
            style: QuranText.arabic(40, color: AppColors.primary, height: 1.5),
          ),
          Text(surah.name, style: text.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(surah.meaning, style: text.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              _Chip(label: surah.type.label),
              _Chip(label: surah.ayahLabel),
            ],
          ),
          if (surah.showsBismillah) ...[
            const SizedBox(height: AppSpacing.xl),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Text(
              bismillah,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: QuranText.arabic(28),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
      ),
    );
  }
}
