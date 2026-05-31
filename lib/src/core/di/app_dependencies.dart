import 'package:just_audio/just_audio.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';

/// Container buat nyimpen dependency global kayak API client & audio player.
class AppDependencies {
  static final QuranApiClient quranApiClient = QuranApiClient();

  static late final AudioPlayer audioPlayer;

  /// Inisialisasi dependency yg butuh late initialization.
  static void init() {
    audioPlayer = AudioPlayer();
  }
}
