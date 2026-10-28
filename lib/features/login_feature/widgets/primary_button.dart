import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';


/// The full-width counterpart to the onboarding screen's circular button —
/// same teal gradient and press language, sized for a form's primary action.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.enabled && !widget.isLoading;

    return AnimatedScale(
      scale: _pressed && isActive ? 0.98 : 1,
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: widget.enabled ? 1 : 0.5,
        duration: AppDurations.fast,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryLight, AppColors.primaryDark],
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : const [],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isActive ? widget.onPressed : null,
              onHighlightChanged: (v) => setState(() => _pressed = v),
              splashColor: AppColors.onPrimary.withValues(alpha: 0.14),
              child: Center(
                child: AnimatedSwitcher(
                  duration: AppDurations.fast,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(scale: anim, child: child),
                  ),
                  child: widget.isLoading
                      ? const SizedBox(
                          key: ValueKey('loading'),
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(
                          widget.label,
                          key: const ValueKey('label'),
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppColors.onPrimary,
                                fontSize: 16,
                              ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}