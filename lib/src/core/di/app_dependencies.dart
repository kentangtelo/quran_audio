import 'package:just_audio/just_audio.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';

/// Simple service locator that holds singleton dependencies used across the app.
///
/// Call [init] once during bootstrap to create the [AudioPlayer] instance.
/// Other dependencies such as [QuranApiClient] are created eagerly as static
/// fields.
class AppDependencies {
  /// Shared HTTP client for the alquran.cloud API.
  static final QuranApiClient quranApiClient = QuranApiClient();

  /// Shared [AudioPlayer] instance used for all playback.
  static late final AudioPlayer audioPlayer;

  /// Initializes lazily-initialized dependencies (currently [audioPlayer]).
  static void init() {
    audioPlayer = AudioPlayer();
  }
}
