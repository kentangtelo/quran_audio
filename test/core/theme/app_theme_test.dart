import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/core/theme/app_theme.dart';

void main() {
  group('AppTheme.light()', () {
    final theme = AppTheme.light();

    test('returns a non-null ThemeData', () {
      expect(theme, isNotNull);
      expect(theme, isA<ThemeData>());
    });

    test('uses Material 3', () {
      expect(theme.useMaterial3, isTrue);
    });

    test('uses Roboto font family', () {
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Roboto');
    });

    test('scaffold background is AppColors.surface', () {
      expect(theme.scaffoldBackgroundColor, AppColors.surface);
    });
  });

  group('AppTheme.dark()', () {
    final theme = AppTheme.dark();

    test('returns a non-null ThemeData', () {
      expect(theme, isNotNull);
      expect(theme, isA<ThemeData>());
    });

    test('uses Material 3', () {
      expect(theme.useMaterial3, isTrue);
    });

    test('uses Roboto font family', () {
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Roboto');
    });

    test('scaffold background is AppColors.surfaceDark', () {
      expect(theme.scaffoldBackgroundColor, AppColors.surfaceDark);
    });
  });

  test('light and dark themes are different instances', () {
    expect(AppTheme.light(), isNot(equals(AppTheme.dark())));
  });
}
