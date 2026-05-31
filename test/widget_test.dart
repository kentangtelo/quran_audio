import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_music/src/app/app_bottom_nav.dart';
import 'package:quran_music/src/app/app_router.dart';
import 'package:quran_music/src/app/app_routes.dart';
import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/core/theme/app_theme.dart';

Widget _wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  group('App smoke tests', () {
    testWidgets('BottomNav renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          AppBottomNav(
            currentIndex: 0,
            onTap: (_) {},
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Surahs'), findsOneWidget);
    });

    test('AppRoutes has expected constants', () {
      expect(AppRoutes.home, '/');
      expect(AppRoutes.search, '/search');
      expect(AppRoutes.surahs, '/surahs');
    });

    test('AppRouter generates route for home', () {
      const settings = RouteSettings(name: AppRoutes.home);
      final route = AppRouter.onGenerateRoute(settings);
      expect(route, isA<Route>());
    });

    test('AppTheme light uses Material 3', () {
      final theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, AppColors.surface);
    });

    test('AppTheme dark uses Material 3', () {
      final theme = AppTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, AppColors.surfaceDark);
    });
  });
}
