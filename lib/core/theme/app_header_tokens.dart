import 'package:flutter/material.dart';

class AppHeaderTokens {
  AppHeaderTokens._();

  static const double minContentHeight = 56.0;
  static const double verticalPadding = 8.0;
  static const double slotSize = 48.0;

  static const Color backgroundColor = Color(0xFFFFFFFF);
  static const Color borderColor = Color(0xFFE5E7EB);
  static const double borderThickness = 1.0;

  static const double backIconSize = 22.0;
  static const Color backIconColor = Color(0xFF1B3B2B);

  static const double brandLogoHeight = 22.0;
  static const double brandLogoGap = 8.0;
  static const double brandTextSize = 15.0;
  static const FontWeight brandTextWeight = FontWeight.w700;
  static const double brandLetterSpacing = 0.6;
  static const Color brandPrimaryColor = Color(0xFF1B3B2B);
  static const Color brandAccentColor = Color(0xFF7CB342);

  static const double titleTextSize = 16.0;
  static const FontWeight titleTextWeight = FontWeight.w700;
  static const double titleLetterSpacing = 0.2;
  static const Color titleColor = Color(0xFF1B3B2B);

  static const double minTextScaleFactor = 1.0;
  static const double maxTextScaleFactor = 1.25;

  static double horizontalPadding(double screenWidth) {
    if (screenWidth < 360.0) return 12.0;
    if (screenWidth < 600.0) return 16.0;
    return 24.0;
  }

  static double bodyTopSpacing(double screenWidth) {
    return screenWidth >= 600.0 ? 20.0 : 16.0;
  }
}

