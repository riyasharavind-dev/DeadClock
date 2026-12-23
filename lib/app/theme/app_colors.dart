import 'package:flutter/material.dart';

/// Centralized solid color palette for DEADclock light and dark themes.
class AppColors {
  const AppColors._();

  static const Color seed = Color(0xFF1F2421);

  // Light theme (default)
  static const Color backgroundLight = Color(0xFFFAF9F6);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE0DFDA);
  static const Color dividerLight = Color(0xFFE5E4DF);
  static const Color primaryTextLight = Color(0xFF161817);
  static const Color secondaryTextLight = Color(0xFF6A6F6C);

  // Dark theme
  static const Color backgroundDark = Color(0xFF121312);
  static const Color surfaceDark = Color(0xFF181A19);
  static const Color borderDark = Color(0xFF2A2D2B);
  static const Color dividerDark = Color(0xFF262927);
  static const Color primaryTextDark = Color(0xFFF5F5F3);
  static const Color secondaryTextDark = Color(0xFF8B908C);
}
