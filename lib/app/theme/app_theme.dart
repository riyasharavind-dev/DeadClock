import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Centralized Material 3 theme configuration for DEADclock.
class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: Brightness.light,
      surface: AppColors.backgroundLight,
    ).copyWith(
      onSurface: AppColors.primaryTextLight,
      onSurfaceVariant: AppColors.secondaryTextLight,
      outlineVariant: AppColors.borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      dividerColor: AppColors.dividerLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundLight,
        foregroundColor: AppColors.primaryTextLight,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.primaryTextLight,
        displayColor: AppColors.primaryTextLight,
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: Brightness.dark,
      surface: AppColors.backgroundDark,
    ).copyWith(
      onSurface: AppColors.primaryTextDark,
      onSurfaceVariant: AppColors.secondaryTextDark,
      outlineVariant: AppColors.borderDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      dividerColor: AppColors.dividerDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundDark,
        foregroundColor: AppColors.primaryTextDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.primaryTextDark,
        displayColor: AppColors.primaryTextDark,
      ),
    );
  }
}
