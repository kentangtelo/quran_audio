import 'package:flutter/material.dart';

import 'package:quran_music/src/app/app.dart';
import 'package:quran_music/src/core/di/app_dependencies.dart';

class AppBootstrap {
  static Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();
    await AppDependencies.init();
    runApp(const App());
  }
}
