import 'package:flutter/material.dart';

import 'package:quran_music/src/core/theme/app_colors.dart';

/// Configures [ThemeData] for the application's light and dark modes.
///
/// Both themes use Material 3 with [AppColors.emerald] as the seed color,
/// the Roboto font family, and a zero-elevation app bar to match the design
/// system.
class AppTheme {
  /// Builds the light [ThemeData] using [AppColors.emerald] as the seed and
  /// [AppColors.surface] as the scaffold background.
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surface,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: AppColors.surface,
        shadowColor: Colors.transparent,
      ),
    );
  }

  /// Builds the dark [ThemeData] using [AppColors.emerald] as the seed and
  /// [AppColors.surfaceDark] as the scaffold background.
  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surfaceDark,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: AppColors.surfaceDark,
        shadowColor: Colors.transparent,
      ),
    );
  }
}
