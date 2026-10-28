import 'package:flutter/material.dart';
import 'package:quran_app/data/models/prayer_model.dart';
import 'package:quran_app/data/prayer_format.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion.dart';

enum PrayerRowState { completed, next, upcoming }

/// One row of the daily timeline: icon, name, time, and its own alarm
/// switch — never a single global switch, per spec.
class PrayerRowTile extends StatelessWidget {
  const PrayerRowTile({
    super.key,
    required this.slot,
    required this.state,
    required this.use24Hour,
    required this.notificationsEnabled,
    required this.onToggleNotification,
    this.onTap,
  });

  final PrayerSlot slot;
  final PrayerRowState state;
  final bool use24Hour;
  final bool notificationsEnabled;
  final ValueChanged<bool> onToggleNotification;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isNext = state == PrayerRowState.next;
    final isCompleted = state == PrayerRowState.completed;

    final iconColor = isNext
        ? AppColors.primary
        : isCompleted
            ? AppColors.textTertiary
            : AppColors.textSecondary;
    final nameColor = isCompleted ? AppColors.textTertiary : AppColors.textPrimary;

    return PressableCard(
      onTap: onTap,
      color: isNext ? AppColors.primary.withValues(alpha: 0.06) : AppColors.surface,
      borderColor: isNext ? AppColors.primary.withValues(alpha: 0.35) : AppColors.border,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isNext ? AppColors.primary.withValues(alpha: 0.12) : AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(slot.name.icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.name.label,
                  style: text.titleMedium?.copyWith(
                    color: nameColor,
                    fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                if (isNext)
                  Text('Next prayer',
                      style: text.bodyMedium?.copyWith(fontSize: 12, color: AppColors.primary)),
              ],
            ),
          ),
          Text(
            formatPrayerTime(slot.time, use24Hour: use24Hour),
            style: text.titleMedium?.copyWith(
              color: isCompleted ? AppColors.textTertiary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch(value: notificationsEnabled, onChanged: onToggleNotification),
        ],
      ),
    );
  }
}