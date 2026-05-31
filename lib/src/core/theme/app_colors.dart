import 'package:flutter/material.dart';

/// Named color palette used throughout the application for a consistent visual
/// identity.
///
/// Includes brand colors (emerald, gold), accent colors (deep ruby, midnight
/// blue), and surface colors for light and dark backgrounds.
class AppColors {
  /// Primary brand green: `0xFF064E3B`.
  static const Color emerald = Color(0xFF064E3B);

  /// Accent gold used for active states and highlights: `0xFFD4AF37`.
  static const Color gold = Color(0xFFD4AF37);

  /// Deep red accent: `0xFF8B0000`.
  static const Color deepRuby = Color(0xFF8B0000);

  /// Dark blue accent: `0xFF191970`.
  static const Color midnightBlue = Color(0xFF191970);

  /// Warm sand tone used for decorative elements: `0xFFC2B280`.
  static const Color warmSand = Color(0xFFC2B280);

  /// Near-black ink for text on light backgrounds: `0xFF0F172A`.
  static const Color ink = Color(0xFF0F172A);

  /// Light surface background: `0xFFF8F7F3`.
  static const Color surface = Color(0xFFF8F7F3);

  /// Dark surface background for dark theme: `0xFF0B1119`.
  static const Color surfaceDark = Color(0xFF0B1119);
}
