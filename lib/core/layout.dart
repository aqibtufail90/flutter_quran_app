import 'package:flutter/material.dart';

import 'responsive.dart';

/// Layout constants for the main app (onboarding has its own, narrower caps in
/// [Responsive]).
class AppLayout {
  const AppLayout._();

  /// Reading and list content never gets wider than this — keeps line length
  /// comfortable on tablets and desktop windows.
  static const double maxContentWidth = 720;

  /// Horizontal page padding, gently scaled from the device's shortest side.
  static double pagePadding(BuildContext context) =>
      (20 * Responsive.scale(context, min: 0.9, max: 1.25)).roundToDouble();
}

/// Centers [child] and caps its width on wide screens.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
        child: child,
      ),
    );
  }
}
