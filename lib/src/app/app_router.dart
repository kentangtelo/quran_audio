import 'package:flutter/material.dart';

import 'package:quran_music/src/app/app_routes.dart';
import 'package:quran_music/src/app/app_shell.dart';

///
class AppRouter {
  ///
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const AppShell(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const AppShell(),
          settings: settings,
        );
    }
  }
}
