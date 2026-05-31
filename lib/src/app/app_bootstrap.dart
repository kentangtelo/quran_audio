import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';

import 'package:quran_music/src/app/app.dart';
import 'package:quran_music/src/core/audio/audio_player_handler.dart';
import 'package:quran_music/src/core/di/app_dependencies.dart';

/// Nge-setup awal aplikasi: init flutter binding, dependency injection, audio service background, terus jalanin UI.
class AppBootstrap {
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

  static AudioPlayerHandler get audioHandler => _audioHandler;
}
