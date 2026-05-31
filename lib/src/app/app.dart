import 'package:flutter/material.dart';

import 'package:quran_music/src/app/app_router.dart';
import 'package:quran_music/src/app/app_routes.dart';
import 'package:quran_music/src/core/theme/app_theme.dart';

/// Root [MaterialApp] widget for the Al-Quran application.
///
/// Configures Material 3 theming using [AppTheme] for both light and dark modes,
/// follows the system [ThemeMode], and sets [AppRoutes.home] as the initial
/// route with [AppRouter.onGenerateRoute] for route generation.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Al-Quran',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
