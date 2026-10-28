import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';


/// Page position indicator. The active dot stretches into a short bar so the
/// current step reads at a glance.
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.activeIndex,
    this.scale = 1,
  });

  final int count;
  final int activeIndex;

  /// Multiplier applied to dot size, from [Responsive.scale].
  final double scale;

  @override
  Widget build(BuildContext context) {
    final dot = 7 * scale;
    final activeWidth = 22 * scale;

    return Semantics(
      label: 'Step ${activeIndex + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final isActive = i == activeIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs * scale),
            height: dot,
            width: isActive ? activeWidth : dot,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          );
        }),
      ),
    );
  }
}