import 'package:just_audio/just_audio.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';

class AppDependencies {
  static final QuranApiClient quranApiClient = QuranApiClient();
  static final AudioPlayer audioPlayer = AudioPlayer();

  static Future<void> init() async {}
}
