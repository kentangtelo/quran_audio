import 'package:flutter/material.dart';

import 'package:quran_music/src/app/app_router.dart';
import 'package:quran_music/src/app/app_routes.dart';
import 'package:quran_music/src/core/theme/app_theme.dart';

///
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Al-Quran',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
