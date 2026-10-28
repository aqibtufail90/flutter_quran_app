import 'package:flutter/material.dart';
import 'package:quran_app/core/animation.dart';
import 'package:quran_app/core/theme/app_theme.dart';


/// Back button, a small gold badge carried over from the onboarding
/// illustration's palette, then a title and subtitle. Shared by all three
/// auth screens so the entrance feels like one continuous surface.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
    this.icon = Icons.menu_book_rounded,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null) ...[
          FadeSlideIn(
            child: _BackButton(onPressed: onBack!),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        FadeSlideIn(
          delay: const Duration(milliseconds: 40),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.goldLight, AppColors.gold],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.onPrimary, size: 24),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(
          delay: const Duration(milliseconds: 90),
          child: Text(title, style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: AppSpacing.sm),
        FadeSlideIn(
          delay: const Duration(milliseconds: 130),
          child: Text(subtitle, style: theme.textTheme.bodyLarge),
        ),
      ],
    );
  }
}

class _BackButton extends StatefulWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_BackButton> createState() => _BackButtonState();
}

class _BackButtonState extends State<_BackButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.9 : 1,
      duration: AppDurations.fast,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onPressed,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}