import 'package:flutter/material.dart';

class AppNavbarTokens {
  AppNavbarTokens._();

  static const double capsuleHeight = 64.0;
  static const double minTapTarget = 48.0;
  static const double horizontalMargin = 16.0;
  static const double maxWidth = 480.0;
  static const double bottomOffset = 12.0;
  static const double outerRadius = 32.0;
  static const double borderThickness = 1.0;
  static const double breathingRoom = 16.0;

  static const Color backgroundColor = Color(0xFFFFFFFF);
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color activePillColor = Color(0xFFEBF3DF);
  static const Color activeColor = Color(0xFF1B3B2B);
  static const Color inactiveColor = Color(0xFF666666);

  static const Duration pillAnimationDuration = Duration(milliseconds: 180);

  static const double minTextScaleFactor = 1.0;
  static const double maxTextScaleFactor = 1.25;

  static double bottomMargin(BuildContext context) {
    return bottomOffset + MediaQuery.viewPaddingOf(context).bottom;
  }

  static double contentBottomPadding(BuildContext context) {
    return capsuleHeight + bottomMargin(context) + breathingRoom;
  }
}
