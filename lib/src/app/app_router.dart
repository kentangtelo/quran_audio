import 'package:flutter/material.dart';

import 'package:quran_music/src/app/app_routes.dart';
import 'package:quran_music/src/app/app_shell.dart';

/// Generates named routes for the application via [onGenerateRoute].
///
/// Currently resolves all routes to [AppShell], which itself manages internal
/// navigation through an [IndexedStack]. Extend the [switch] statement to add
/// new top-level routes.
class AppRouter {
  /// Produces a [MaterialPageRoute] for the given [settings].
  ///
  /// [settings.name] is matched against [AppRoutes] constants. Unknown routes
  /// fall back to [AppShell].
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
