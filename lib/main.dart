import 'package:quran_music/src/app/app_bootstrap.dart';

/// Application entry point.
///
/// Bootstraps the app by initializing dependencies, the audio service, and
/// launching the [MaterialApp] widget tree via [AppBootstrap.run].
Future<void> main() async {
  await AppBootstrap.run();
}
