import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ---------------------------------------------------------------------------
/// Design system for the Quran app.
///
/// The onboarding screen is the visual foundation: every token used there lives
/// here, so the rest of the app inherits the same language.
/// ---------------------------------------------------------------------------

class AppColors {
  const AppColors._();

  /// Page background — warm paper white, easy on the eyes for long reading.
  static const Color background = Color(0xFFF8F6F1);

  /// Raised surfaces (cards, sheets, bottom nav).
  static const Color surface = Color(0xFFFFFFFF);

  /// Slightly recessed fills (chips, image placeholders, dividers).
  static const Color surfaceMuted = Color(0xFFF0ECE3);

  /// Primary action colour — the deep teal from the reference button.
  static const Color primary = Color(0xFF12808E);
  static const Color primaryDark = Color(0xFF0B6470);
  static const Color primaryLight = Color(0xFF1AA0B0);

  /// Accent — the gold of the crescent, lanterns and rehal.
  static const Color gold = Color(0xFFC49A4C);
  static const Color goldLight = Color(0xFFE6C88A);
  static const Color goldPale = Color(0xFFF3E6CC);

  /// Deep navy carried over from the reference, used as ink instead of a fill.
  static const Color textPrimary = Color(0xFF12283F);
  static const Color textSecondary = Color(0xFF6B7F92);
  static const Color textTertiary = Color(0xFF9AA8B5);

  static const Color border = Color(0xFFE7E1D6);
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Warm light used behind the hero image.
  static const Color glow = Color(0xFFF6D79A);
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  /// Horizontal page gutter used across the app.
  static const double gutter = 28;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 999;
}

class AppDurations {
  const AppDurations._();

  static const Duration fast = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 700);

  /// The slow "breathing" loop on the hero image.
  static const Duration float = Duration(seconds: 6);
}

/// Typography pairing:
///   Marcellus         — display. Roman capitals, calm and unhurried; reads as
///                       devotional without tipping into decorative script.
///   Plus Jakarta Sans — body and UI. Open counters and a tall x-height keep
///                       long translation text legible at small sizes.
class AppTypography {
  const AppTypography._();

  static TextTheme textTheme() {
    final base = GoogleFonts.plusJakartaSansTextTheme();

    return base.copyWith(
      displaySmall: GoogleFonts.marcellus(
        fontSize: 36,
        height: 1.20,
        letterSpacing: 0.2,
        color: AppColors.textPrimary,
      ),
      headlineMedium: GoogleFonts.marcellus(
        fontSize: 26,
        height: 1.28,
        letterSpacing: 0.2,
        color: AppColors.textPrimary,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 17,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 1.65,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 1.6,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.gold,
      onSecondary: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      outline: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: AppTypography.textTheme(),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}