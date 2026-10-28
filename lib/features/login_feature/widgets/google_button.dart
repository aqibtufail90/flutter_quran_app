import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';


/// Outlined "Continue with Google" button. The mark is drawn with
/// CustomPainter rather than pulled from the network, so it renders
/// instantly and never shows a broken-image state.
class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key, required this.onPressed, this.enabled = true});

  final VoidCallback onPressed;
  final bool enabled;

  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: widget.enabled ? 1 : 0.5,
        duration: AppDurations.fast,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.enabled ? widget.onPressed : null,
              onHighlightChanged: (v) => setState(() => _pressed = v),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CustomPaint(painter: _GoogleMarkPainter()),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'Continue with Google',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final stroke = size.width * 0.22;
    final ringRadius = r - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: ringRadius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    const start = -0.35; // radians, matches the real mark's rotation
    const quarter = 1.5708; // pi / 2

    canvas.drawArc(rect, start, quarter - 0.06, false, paint..color = _red);
    canvas.drawArc(rect, start + quarter, quarter - 0.06, false, paint..color = _green);
    canvas.drawArc(
      rect,
      start + quarter * 2,
      quarter - 0.06,
      false,
      paint..color = _yellow,
    );
    canvas.drawArc(
      rect,
      start + quarter * 3,
      quarter - 0.06,
      false,
      paint..color = _blue,
    );

    // The crossbar, sized and placed like the real mark's horizontal stroke.
    final barPaint = Paint()..color = _blue;
    canvas.drawRect(
      Rect.fromLTWH(center.dx - 0.02, center.dy - stroke * 0.42, r * 0.92, stroke * 0.84),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}