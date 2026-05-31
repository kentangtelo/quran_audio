import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:quran_music/src/data/models/ayah_model.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/data/models/surah_model.dart';

/// HTTP client for the [alquran.cloud](https://alquran.cloud) REST API.
///
/// Queries surah lists, ayah collections, and reciter editions. Also provides
/// static helpers for building CDN audio URLs served from `cdn.islamic.network`.
class QuranApiClient {
  /// Creates a client. Optionally accepts a custom [http.Client] for testing.
  QuranApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _baseUrl = 'https://api.alquran.cloud/v1';
  static const String _cdnSurahBaseUrl =
      'https://cdn.islamic.network/quran/audio-surah';
  static const String _cdnAyahBaseUrl =
      'https://cdn.islamic.network/quran/audio';

  /// Builds a full-surah MP3 URL for the given [surahNumber], [reciterCode],
  /// and optional [bitrate] (default 128).
  static String buildSurahAudioUrl({
    required int surahNumber,
    required String reciterCode,
    int bitrate = 128,
  }) {
    log(
      "buildSurahAudioUrl: surahNumber=$surahNumber, reciterCode=$reciterCode, bitrate=$bitrate",
    );
    log("$_cdnSurahBaseUrl/$bitrate/$reciterCode/$surahNumber.mp3");
    return '$_cdnSurahBaseUrl/$bitrate/$reciterCode/$surahNumber.mp3';
  }

  /// Builds a per-ayah MP3 URL for the given [ayahNumber], [reciterCode],
  /// and optional [bitrate] (default 128).
  static String buildAyahAudioUrl({
    required int ayahNumber,
    required String reciterCode,
    int bitrate = 128,
  }) {
    log(
      "buildAyahAudioUrl: ayahNumber=$ayahNumber, reciterCode=$reciterCode, bitrate=$bitrate",
    );
    log("$_cdnAyahBaseUrl/$bitrate/$reciterCode/$ayahNumber.mp3");
    return '$_cdnAyahBaseUrl/$bitrate/$reciterCode/$ayahNumber.mp3';
  }

  /// Fetches the complete list of [SurahModel] from the API.
  ///
  /// Throws on non-200 responses.
  Future<List<SurahModel>> fetchSurahs() async {
    final uri = Uri.parse('$_baseUrl/surah');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load surahs');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final data = payload['data'] as List<dynamic>;

    return data
        .map((item) => SurahModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Fetches available reciter editions, filtered by optional
  /// [allowedCodes], [requiredType], and [requiredFormat].
  ///
  /// Typically called with `format=audio&language=ar` to retrieve Arabic
  /// audio editions only.
  Future<List<ReciterEditionModel>> fetchReciters({
    List<String>? allowedCodes,
    String? requiredType,
    String? requiredFormat,
  }) async {
    final uri = Uri.parse('$_baseUrl/edition?format=audio&language=ar');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load reciters');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final data = payload['data'] as List<dynamic>;
    var editions = data
        .map(
          (item) => ReciterEditionModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();

    if (requiredType != null && requiredType.isNotEmpty) {
      editions = editions
          .where((edition) => edition.type == requiredType)
          .toList();
    }

    if (requiredFormat != null && requiredFormat.isNotEmpty) {
      editions = editions
          .where((edition) => edition.format == requiredFormat)
          .toList();
    }

    if (allowedCodes == null || allowedCodes.isEmpty) {
      return editions;
    }

    final allowed = allowedCodes.toSet();
    return editions
        .where((edition) => allowed.contains(edition.identifier))
        .toList();
  }

  /// Fetches all ayahs (verses) for a given [surahNumber].
  ///
  /// Returns a list of [AyahModel] objects parsed from the API response.
  Future<List<AyahModel>> fetchSurahAyahs(int surahNumber) async {
    final uri = Uri.parse('$_baseUrl/surah/$surahNumber');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load ayahs');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final data = payload['data'] as Map<String, dynamic>;
    final ayahs = data['ayahs'] as List<dynamic>;

    return ayahs
        .map((item) => AyahModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
