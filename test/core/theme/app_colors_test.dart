import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('all color constants are non-null', () {
      expect(AppColors.emerald, isNotNull);
      expect(AppColors.gold, isNotNull);
      expect(AppColors.deepRuby, isNotNull);
      expect(AppColors.midnightBlue, isNotNull);
      expect(AppColors.warmSand, isNotNull);
      expect(AppColors.ink, isNotNull);
      expect(AppColors.surface, isNotNull);
      expect(AppColors.surfaceDark, isNotNull);
    });

    test('emerald hex value', () {
      expect(AppColors.emerald, const Color(0xFF064E3B));
    });

    test('gold hex value', () {
      expect(AppColors.gold, const Color(0xFFD4AF37));
    });

    test('deepRuby hex value', () {
      expect(AppColors.deepRuby, const Color(0xFF8B0000));
    });

    test('midnightBlue hex value', () {
      expect(AppColors.midnightBlue, const Color(0xFF191970));
    });

    test('warmSand hex value', () {
      expect(AppColors.warmSand, const Color(0xFFC2B280));
    });

    test('ink hex value', () {
      expect(AppColors.ink, const Color(0xFF0F172A));
    });

    test('surface hex value', () {
      expect(AppColors.surface, const Color(0xFFF8F7F3));
    });

    test('surfaceDark hex value', () {
      expect(AppColors.surfaceDark, const Color(0xFF0B1119));
    });

    test('all colors produce valid Color objects', () {
      expect(AppColors.emerald, isA<Color>());
      expect(AppColors.gold, isA<Color>());
      expect(AppColors.deepRuby, isA<Color>());
      expect(AppColors.midnightBlue, isA<Color>());
      expect(AppColors.warmSand, isA<Color>());
      expect(AppColors.ink, isA<Color>());
      expect(AppColors.surface, isA<Color>());
      expect(AppColors.surfaceDark, isA<Color>());
    });
  });
}
