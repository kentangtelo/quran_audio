import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';

import 'package:quran_music/src/app/app.dart';
import 'package:quran_music/src/core/audio/audio_player_handler.dart';
import 'package:quran_music/src/core/di/app_dependencies.dart';

/// Bootstraps the application lifecycle.
///
/// Initializes Flutter bindings, dependency injection via [AppDependencies.init],
/// the background [AudioService] with an [AudioPlayerHandler], and launches the
/// [App] widget tree.
class AppBootstrap {
  /// Initializes the Flutter engine binding, service locator, audio service,
  /// and runs the [App] widget.
  static Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();
    AppDependencies.init();
    _audioHandler = await AudioService.init(
      builder: () => AudioPlayerHandler(AppDependencies.audioPlayer),
      config: AudioServiceConfig(
        androidNotificationChannelId: 'com.example.quran_music.audio',
        androidNotificationChannelName: 'Al-Quran Playback',
        androidNotificationChannelDescription: 'Shows audio playback controls',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'mipmap/ic_launcher',
      ),
    );
    runApp(const App());
  }

  static late final AudioPlayerHandler _audioHandler;

  /// The singleton [AudioPlayerHandler] instance created during [run].
  static AudioPlayerHandler get audioHandler => _audioHandler;
}
