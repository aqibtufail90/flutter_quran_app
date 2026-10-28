import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';


/// Circular hero photograph for the onboarding pages.
///
/// Motion, in layers:
///   1. a slow vertical float + scale "breath" that never stops;
///   2. a thin gold ring that rotates once every 40s;
///   3. a crossfade whenever [imageUrl] changes as the user swipes.
///
/// All of it is suppressed when the platform reports reduced-motion.
class OnboardingHeroImage extends StatefulWidget {
  const OnboardingHeroImage({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  State<OnboardingHeroImage> createState() => _OnboardingHeroImageState();
}

class _OnboardingHeroImageState extends State<OnboardingHeroImage>
    with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: AppDurations.float,
  );

  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  bool _loopsRunning = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!reduceMotion && !_loopsRunning) {
      _float.repeat(reverse: true);
      _ring.repeat();
      _loopsRunning = true;
    } else if (reduceMotion && _loopsRunning) {
      _float.stop();
      _ring.stop();
      _loopsRunning = false;
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(
          constraints.maxWidth,
          constraints.maxHeight * 0.88,
        );

        return Center(
          child: AnimatedBuilder(
            animation: _float,
            builder: (context, child) {
              final t = Curves.easeInOut.transform(_float.value);
              return Transform.translate(
                offset: Offset(0, -6 + t * 12),
                child: Transform.scale(scale: 0.985 + t * 0.03, child: child),
              );
            },
            child: SizedBox(
              width: diameter,
              height: diameter,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Warm halo behind the photograph.
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.glow.withValues(alpha: 0.38),
                          AppColors.glow.withValues(alpha: 0),
                        ],
                        stops: const [0.62, 1],
                      ),
                    ),
                  ),

                  // Slowly rotating gold ring.
                  AnimatedBuilder(
                    animation: _ring,
                    builder: (context, _) => Transform.rotate(
                      angle: _ring.value * 2 * math.pi,
                      child: CustomPaint(
                        size: Size.square(diameter * 0.97),
                        painter: _GoldRingPainter(),
                      ),
                    ),
                  ),

                  // The photograph.
                  Padding(
                    padding: EdgeInsets.all(diameter * 0.055),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textPrimary.withValues(alpha: 0.12),
                            blurRadius: 34,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: AnimatedSwitcher(
                          duration: AppDurations.slow,
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          layoutBuilder: (current, previous) => Stack(
                            fit: StackFit.expand,
                            children: [...previous, if (current != null) current],
                          ),
                          transitionBuilder: (child, animation) => FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 1.06, end: 1)
                                  .animate(animation),
                              child: child,
                            ),
                          ),
                          child: _Photo(
                            key: ValueKey(widget.imageUrl),
                            url: widget.imageUrl,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      fadeInDuration: AppDurations.medium,
      placeholder: (_, __) => const _PhotoPlaceholder(),
      errorWidget: (_, __, ___) => const _PhotoFallback(),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.gold,
          ),
        ),
      ),
    );
  }
}

/// Shown when the device is offline. Keeps the composition intact rather than
/// collapsing the layout, and says what to do about it.
class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.goldPale,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.menu_book_rounded,
                color: AppColors.gold,
                size: 44,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Connect to load the image',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A hairline gold ring broken into arcs, so its rotation is visible.
class _GoldRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = AppColors.gold.withValues(alpha: 0.55);

    const arcs = 3;
    const sweep = (2 * math.pi / arcs) * 0.74;
    for (var i = 0; i < arcs; i++) {
      canvas.drawArc(rect, (2 * math.pi / arcs) * i, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}