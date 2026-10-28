import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';


enum _Strength { empty, weak, fair, strong }

/// A thin bar that fills and recolors as the password gets stronger. Purely
/// a heuristic (length + character variety) to nudge users, not validation.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.password});

  final String password;

  _Strength get _strength {
    if (password.isEmpty) return _Strength.empty;
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$&*~%^()\-_=+]').hasMatch(password)) score++;

    if (score <= 1) return _Strength.weak;
    if (score <= 2) return _Strength.fair;
    return _Strength.strong;
  }

  (double, Color, String) get _visual {
    switch (_strength) {
      case _Strength.empty:
        return (0, AppColors.border, '');
      case _Strength.weak:
        return (0.34, const Color(0xFFB3462C), 'Weak');
      case _Strength.fair:
        return (0.67, AppColors.gold, 'Fair');
      case _Strength.strong:
        return (1, AppColors.primary, 'Strong');
    }
  }

  @override
  Widget build(BuildContext context) {
    final (fraction, color, label) = _visual;

    return AnimatedOpacity(
      duration: AppDurations.fast,
      opacity: password.isEmpty ? 0 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: [
                  const ColoredBox(color: AppColors.surfaceMuted),
                  AnimatedFractionallySizedBox(
                    duration: AppDurations.medium,
                    curve: Curves.easeOut,
                    widthFactor: fraction,
                    child: ColoredBox(color: color),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}