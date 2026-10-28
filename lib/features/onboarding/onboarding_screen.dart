import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_app/core/theme/app_theme.dart';
import 'package:quran_app/features/onboarding/widgets/page_dot.dart';

import '../../core/responsive.dart';
import 'widgets/circle_action_button.dart';
import 'widgets/onboarding_hero_image.dart';

class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.body,
    required this.imageUrl,
  });

  final String title;
  final String body;
  final String imageUrl;
}

/// Photography from Unsplash (free for commercial use, no attribution needed).
/// Swap these for your own art direction or bundle them as assets before
/// shipping — the widget takes any URL.
const List<OnboardingPageData> kOnboardingPages = [
  OnboardingPageData(
    title: 'Connect with\nthe Quran',
    body: 'Build a deeper connection with the Quran '
        'through daily recitation and reflection.',
    imageUrl: 'https://images.unsplash.com/photo-1576764402988-7143f9cca90a'
        '?auto=format&fit=crop&w=900&q=80',
  ),
  OnboardingPageData(
    title: 'Read at\nyour own pace',
    body: 'Clear Arabic script with translation and tafsir, '
        'laid out for long, unhurried reading.',
    imageUrl: 'https://images.unsplash.com/photo-1616422840391-fa670d4b2ae7'
        '?auto=format&fit=crop&w=900&q=80',
  ),
  OnboardingPageData(
    title: 'Keep your\nplace, always',
    body: 'Bookmarks, a gentle daily reminder, and your last verse '
        'waiting wherever you left it.',
    imageUrl: 'https://images.unsplash.com/photo-1624345690118-d303350f7445'
        '?auto=format&fit=crop&w=900&q=80',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.onFinished});

  /// Called once the last page is completed.
  final VoidCallback? onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  int _index = 0;

  /// Drives the one-time entrance sequence: image, then title, then body,
  /// then the controls.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    _entrance.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == kOnboardingPages.length - 1) {
      widget.onFinished?.call();
      return;
    }
    _controller.nextPage(
      duration: AppDurations.medium,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // A single ceiling on text scale for this screen: the layout below is
    // built on bounded flex on purpose (no internal scrolling, so the scene
    // never jumps mid-read), and that only works with a cap on how large
    // accessibility text settings can push it. Content still grows up to a
    // generous +30% over the base size.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: Responsive.clampedTextScaler(context),
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape = constraints.maxWidth > constraints.maxHeight;
                return isLandscape
                    ? _LandscapeLayout(
                        index: _index,
                        controller: _controller,
                        entrance: _entrance,
                        onPageChanged: (i) => setState(() => _index = i),
                        onNext: _next,
                      )
                    : _PortraitLayout(
                        index: _index,
                        controller: _controller,
                        entrance: _entrance,
                        onPageChanged: (i) => setState(() => _index = i),
                        onNext: _next,
                      );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Default layout: image stacked over copy over controls. Used for phones
/// and tablets held upright. On tablets and desktop browser windows the
/// whole column is capped and centered, so it reads as one composed piece
/// rather than a phone screen stretched edge to edge.
class _PortraitLayout extends StatelessWidget {
  const _PortraitLayout({
    required this.index,
    required this.controller,
    required this.entrance,
    required this.onPageChanged,
    required this.onNext,
  });

  final int index;
  final PageController controller;
  final AnimationController entrance;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final scale = Responsive.scale(context);
    final gutter = AppSpacing.gutter * scale;
    final isLast = index == kOnboardingPages.length - 1;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Column(
            children: [
              // ── Hero image ──────────────────────────────────────────
              Expanded(
                flex: 5,
                child: _Entrance(
                  controller: entrance,
                  begin: 0,
                  end: 0.62,
                  offsetY: 26,
                  child: OnboardingHeroImage(
                    imageUrl: kOnboardingPages[index].imageUrl,
                  ),
                ),
              ),

              SizedBox(height: AppSpacing.xl * scale),

              // ── Copy ─────────────────────────────────────────────────
              // Flex-based, not a guessed fixed height: the exact height
              // needed varies with text scale, window width (more wrap =
              // more lines) and which page is showing, so it's given a
              // share of the real available space instead of a number.
              // _OnboardingCopyPageView is itself scroll-safe underneath,
              // so even an extreme combination just scrolls in place
              // rather than overflowing.
              Expanded(
                flex: 3,
                child: _OnboardingCopyPageView(
                  controller: controller,
                  entrance: entrance,
                  onPageChanged: onPageChanged,
                ),
              ),

              SizedBox(height: AppSpacing.md * scale),

              // ── Indicator ────────────────────────────────────────────
              _Entrance(
                controller: entrance,
                begin: 0.46,
                end: 1,
                offsetY: 14,
                child: PageDots(
                  count: kOnboardingPages.length,
                  activeIndex: index,
                  scale: scale,
                ),
              ),

              SizedBox(height: AppSpacing.xl * scale),

              // ── Action ───────────────────────────────────────────────
              _Entrance(
                controller: entrance,
                begin: 0.54,
                end: 1,
                offsetY: 12,
                child: CircleActionButton(
                  onPressed: onNext,
                  semanticLabel: isLast ? 'Start reading' : 'Next',
                  icon: isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  diameter: 72 * scale,
                ),
              ),

              SizedBox(height: media.size.height * 0.02 + AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

/// Used when the device is wider than it is tall: phones rotated, tablets
/// and foldables in landscape, and desktop browser windows. The hero moves
/// to one side so neither the image nor the copy has to fight the other for
/// the limited vertical space.
class _LandscapeLayout extends StatelessWidget {
  const _LandscapeLayout({
    required this.index,
    required this.controller,
    required this.entrance,
    required this.onPageChanged,
    required this.onNext,
  });

  final int index;
  final PageController controller;
  final AnimationController entrance;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    final gutter = AppSpacing.gutter * scale;
    final isLast = index == kOnboardingPages.length - 1;

    return Center(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: Responsive.maxLandscapeWidth(context)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: gutter,
            vertical: AppSpacing.md * scale,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Hero image ────────────────────────────────────────────
              Expanded(
                flex: 5,
                child: _Entrance(
                  controller: entrance,
                  begin: 0,
                  end: 0.62,
                  offsetY: 0,
                  offsetX: -24,
                  child: OnboardingHeroImage(
                    imageUrl: kOnboardingPages[index].imageUrl,
                  ),
                ),
              ),

              SizedBox(width: AppSpacing.xxl * scale),

              // ── Copy + controls ──────────────────────────────────────
              Expanded(
                flex: 6,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _OnboardingCopyPageView(
                        controller: controller,
                        entrance: entrance,
                        onPageChanged: onPageChanged,
                        align: TextAlign.left,
                      ),
                    ),
                    _Entrance(
                      controller: entrance,
                      begin: 0.46,
                      end: 1,
                      offsetY: 14,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: PageDots(
                          count: kOnboardingPages.length,
                          activeIndex: index,
                          scale: scale,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl * scale),
                    _Entrance(
                      controller: entrance,
                      begin: 0.54,
                      end: 1,
                      offsetY: 12,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: CircleActionButton(
                          onPressed: onNext,
                          semanticLabel: isLast ? 'Start reading' : 'Next',
                          icon: isLast
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          diameter: 64 * scale,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The swipeable title + body, shared by both layouts. [align] switches
/// between the centred phone treatment and the left-aligned landscape one.
class _OnboardingCopyPageView extends StatelessWidget {
  const _OnboardingCopyPageView({
    required this.controller,
    required this.entrance,
    required this.onPageChanged,
    this.align = TextAlign.center,
  });

  final PageController controller;
  final AnimationController entrance;
  final ValueChanged<int> onPageChanged;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final crossAxis =
        align == TextAlign.center ? CrossAxisAlignment.center : CrossAxisAlignment.start;

    return PageView.builder(
      controller: controller,
      itemCount: kOnboardingPages.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, i) {
        final page = kOnboardingPages[i];

        // However much height the parent hands this page, the content
        // fills and centers within it when it fits — and quietly scrolls
        // instead of overflowing on the rare combination (narrow window +
        // large text scale + a long translation) where it doesn't. This is
        // what makes the screen overflow-proof rather than relying on a
        // height guess that can be wrong for some device/text-scale pair.
        return LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: crossAxis,
                    children: [
                      _Entrance(
                        controller: entrance,
                        begin: 0.24,
                        end: 0.82,
                        offsetY: 20,
                        child: Text(
                          page.title,
                          textAlign: align,
                          style: theme.textTheme.displaySmall,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _Entrance(
                        controller: entrance,
                        begin: 0.34,
                        end: 0.92,
                        offsetY: 18,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 380),
                          child: Text(
                            page.body,
                            textAlign: align,
                            style: theme.textTheme.bodyLarge,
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
      },
    );
  }
}

/// Fades and lifts (or slides) a child into place over a slice of the parent
/// timeline, so the screen assembles in one orchestrated moment instead of
/// all at once.
class _Entrance extends StatelessWidget {
  const _Entrance({
    required this.controller,
    required this.begin,
    required this.end,
    this.offsetY = 0,
    this.offsetX = 0,
    required this.child,
  });

  final AnimationController controller;
  final double begin;
  final double end;
  final double offsetY;
  final double offsetX;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final curve = CurvedAnimation(
      parent: controller,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(
            (1 - curve.value) * offsetX,
            (1 - curve.value) * offsetY,
          ),
          child: child,
        ),
      ),
      child: child,
    );
  }
}