import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Color, typography, spacing, and motion tokens from DesignSystem.dc.html.
class AppColors {
  const AppColors._();

  static const Color ink = Color(0xFF000000);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF4F4F4);
  static const Color line = Color(0xFFE5E5E5);
  static const Color muted = Color(0xFF6B6B6B);
  static const Color bodyMuted = Color(0xFF525252);
  static const Color subtitleMuted = Color(0xFF404040);
  static const Color captionLight = Color(0xFFA3A3A3);

  static const Color statusGreen = Color(0xFF15803D);
  static const Color statusGreenBright = Color(0xFF22C55E);
  static const Color statusGreenSoft = Color(0xFFDCFCE7);
  static const Color statusGreenDark = Color(0xFF14532D);

  static const Color dangerRed = Color(0xFFB91C1C);
  static const Color dangerRedSoft = Color(0xFFFEE2E2);
  static const Color loginErrorText = Color(0xFFFCA5A5);

  static const Color cardDark = Color(0xFF05060D);
  static const Color cardStack1 = Color(0xFF262626);
  static const Color cardStack2 = Color(0xFF5C5C5C);
  static const Color detailDarkBg = Color(0xFF000510);
  static const Color detailDarkMuted = Color(0xFF9AA6BA);
  static const Color deliveredCardBg = Color(0xFF767676);

  static const Color loginBgTop = Color(0xFF1E1E1E);
  static const Color loginBgMid = Color(0xFF050505);
  static const Color loginInputBg = Color(0xFF0E0E0E);
  static const Color loginInputBorder = Color(0xFF2E2E2E);
}

class AppRadii {
  const AppRadii._();

  static const double card = 28;
  static const double panel = 20;
  static const double accountCard = 22;
  static const double button = 14;
  static const double secondaryButton = 12;
  static const double pill = 999;
}

class AppMotion {
  const AppMotion._();

  static const Duration cardSwipe = Duration(milliseconds: 220);
  static const Duration acceptFly = Duration(milliseconds: 260);
  static const Duration sheet = Duration(milliseconds: 320);
  static const Curve sheetCurve = Cubic(0.2, 0.8, 0.2, 1.0);
}

ThemeData buildGlceerTheme() {
  final fontFamily = GoogleFonts.manrope().fontFamily;
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: const ColorScheme.light(
      primary: AppColors.ink,
      onPrimary: AppColors.paper,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
      secondary: AppColors.statusGreen,
      onSecondary: AppColors.paper,
      error: AppColors.dangerRed,
    ),
    dividerColor: AppColors.line,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
