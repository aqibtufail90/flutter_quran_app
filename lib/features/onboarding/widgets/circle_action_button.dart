import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';


/// The round teal button from the reference, with two bits of motion:
/// a soft halo that pulses outward to draw the eye, and a press-down scale.
class CircleActionButton extends StatefulWidget {
  const CircleActionButton({
    super.key,
    required this.onPressed,
    required this.semanticLabel,
    this.icon = Icons.arrow_forward_rounded,
    this.diameter = 72,
  });

  final VoidCallback onPressed;
  final String semanticLabel;
  final IconData icon;
  final double diameter;

  @override
  State<CircleActionButton> createState() => _CircleActionButtonState();
}

class _CircleActionButtonState extends State<CircleActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  bool _pressed = false;
  bool _pulsing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!reduceMotion && !_pulsing) {
      _pulse.repeat();
      _pulsing = true;
    } else if (reduceMotion && _pulsing) {
      _pulse.stop();
      _pulsing = false;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.diameter;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: SizedBox(
        width: d * 1.7,
        height: d * 1.7,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Expanding halo.
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                final t = _pulse.value;
                return IgnorePointer(
                  child: Container(
                    width: d * (1 + t * 0.62),
                    height: d * (1 + t * 0.62),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(
                        alpha: 0.16 * (1 - t),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Button.
            AnimatedScale(
              scale: _pressed ? 0.92 : 1,
              duration: AppDurations.fast,
              curve: Curves.easeOut,
              child: Container(
                width: d,
                height: d,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryLight, AppColors.primaryDark],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.30),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: widget.onPressed,
                    onHighlightChanged: (v) => setState(() => _pressed = v),
                    splashColor: AppColors.onPrimary.withValues(alpha: 0.16),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: AppDurations.fast,
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Icon(
                          widget.icon,
                          key: ValueKey(widget.icon),
                          color: AppColors.onPrimary,
                          size: d * 0.36,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}