import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:quran_app/data/prayer_format.dart';
import 'package:quran_app/state/prayer_controller.dart';

import '../../../core/theme/app_theme.dart';
import '../../../state/settings_controller.dart';


/// The prominent "Next Prayer" card, styled exactly like the existing
/// Continue Reading card (same primary-fill treatment) so Prayer reads as
/// part of the same app rather than a bolted-on section.
class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({
    super.key,
    required this.controller,
    required this.settings,
    this.compact = false,
    this.onTap,
  });

  final PrayerController controller;
  final SettingsController settings;

  /// Compact = the small Home widget. Full = the Prayer Times screen header.
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (compact && controller.status == PrayerLoadStatus.needsLocation) {
          return _CompactSetupPrompt(onTap: onTap);
        }
        if (controller.status != PrayerLoadStatus.ready ||
            controller.nextPrayer == null) {
          return const SizedBox.shrink();
        }
        return compact ? _CompactCard(controller: controller, settings: settings, onTap: onTap)
            : _FullCard(controller: controller, settings: settings);
      },
    );
  }
}

class _FullCard extends StatelessWidget {
  const _FullCard({required this.controller, required this.settings});

  final PrayerController controller;
  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final soft = AppColors.onPrimary.withValues(alpha: 0.78);
    final label = controller.isCountingToTomorrow
        ? "Tomorrow's Fajr"
        : controller.nextPrayer!.label;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NEXT PRAYER',
            style: text.labelLarge?.copyWith(
              fontSize: 12,
              letterSpacing: 1.2,
              color: AppColors.goldLight,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(label, style: text.displaySmall?.copyWith(color: AppColors.onPrimary)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            formatPrayerTime(controller.nextPrayerTime!, use24Hour: settings.use24HourFormat),
            style: text.titleMedium?.copyWith(color: soft),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              const Icon(Icons.timer_outlined, size: 18, color: AppColors.goldLight),
              const SizedBox(width: AppSpacing.sm),
              Text('Starts in', style: text.bodyMedium?.copyWith(color: soft)),
              const SizedBox(width: AppSpacing.sm),
              ValueListenableBuilder<Duration>(
                valueListenable: controller.countdown,
                builder: (context, remaining, _) => Text(
                  formatCountdownClock(remaining),
                  style: text.titleMedium?.copyWith(
                    color: AppColors.onPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shown on Home instead of the countdown when location hasn't been granted
/// yet — a nudge, not a dead end. The Prayer Times screen has the full
/// explanation and retry flow.
class _CompactSetupPrompt extends StatelessWidget {
  const _CompactSetupPrompt({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.goldPale,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(Icons.location_on_outlined, color: AppColors.gold),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Set up prayer times', style: text.titleMedium?.copyWith(fontSize: 15)),
                    Text(
                      'Enable location to see your next prayer',
                      style: text.bodyMedium?.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.controller, required this.settings, this.onTap});

  final PrayerController controller;
  final SettingsController settings;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final soft = AppColors.onPrimary.withValues(alpha: 0.78);
    final label = controller.isCountingToTomorrow
        ? "Tomorrow's Fajr"
        : controller.nextPrayer!.label;

    return Material(
      color: AppColors.primary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.onPrimary.withValues(alpha: 0.06),
        highlightColor: AppColors.onPrimary.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.onPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(controller.nextPrayer!.icon, color: AppColors.goldLight),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT PRAYER',
                      style: text.labelLarge?.copyWith(
                        fontSize: 11,
                        letterSpacing: 1.0,
                        color: AppColors.goldLight,
                      ),
                    ),
                    Text(
                      '$label · ${formatPrayerTime(controller.nextPrayerTime!, use24Hour: settings.use24HourFormat)}',
                      style: text.titleMedium?.copyWith(
                        color: AppColors.onPrimary,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    ValueListenableBuilder<Duration>(
                      valueListenable: controller.countdown,
                      builder: (context, remaining, _) => Text(
                        'Starts in ${formatCountdownShort(remaining)}',
                        style: text.bodyMedium?.copyWith(color: soft, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right_rounded, color: AppColors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}