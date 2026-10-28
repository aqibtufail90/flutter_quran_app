import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';


/// A small animated checkbox — box fills and its check mark scales in — used
/// for "Remember me" and "I agree to the Terms". The label itself is
/// tappable, since that's most of the hit target on a checkbox row.
class AuthCheckbox extends StatelessWidget {
  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppDurations.fast,
              curve: Curves.easeOut,
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: value ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: value ? AppColors.primary : AppColors.border,
                  width: 1.4,
                ),
              ),
              child: AnimatedScale(
                scale: value ? 1 : 0,
                duration: AppDurations.fast,
                curve: Curves.easeOutBack,
                child: const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: label),
          ],
        ),
      ),
    );
  }
}