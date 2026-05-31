import 'package:just_audio/just_audio.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';

class AppDependencies {
  static final QuranApiClient quranApiClient = QuranApiClient();
  static late final AudioPlayer audioPlayer;

  static void init() {
    audioPlayer = AudioPlayer();
  }
}
