import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme/app_theme.dart';

/// Arabic typography for Quranic text.
///
/// Amiri Quran is designed for Mushaf-style rendering (stacked marks, small
/// alef, waqf signs). Generous line height keeps diacritics from colliding.
/// Tip: bundle the font as an asset for fully offline first launch.
class QuranText {
  const QuranText._();

  static TextStyle arabic(
    double size, {
    Color color = AppColors.textPrimary,
    double height = 2.0,
  }) =>
      GoogleFonts.amiriQuran(fontSize: size, height: height, color: color);
}
