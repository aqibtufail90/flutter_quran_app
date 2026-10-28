import 'package:flutter/material.dart';

class Responsive {
  const Responsive._();

  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 1024;
  
  static const double _anchorWidth = 390;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static bool isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  static double scale(
    BuildContext context, {
    double min = 0.85,
    double max = 1.3,
  }) {
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    return (shortest / _anchorWidth).clamp(min, max);
  }
  
  static double maxContentWidth(BuildContext context) {
    if (isDesktop(context)) return 480;
    if (isTablet(context)) return 460;
    return double.infinity;
  }

  static double maxLandscapeWidth(BuildContext context) {
    if (isDesktop(context)) return 920;
    return double.infinity;
  }
  
  static TextScaler clampedTextScaler(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return scaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3);
  }
}