import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:quran_music/src/data/models/ayah_model.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/data/models/surah_model.dart';

class QuranApiClient {
  QuranApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _baseUrl = 'https://api.alquran.cloud/v1';
  static const String _cdnSurahBaseUrl =
      'https://cdn.islamic.network/quran/audio-surah';
  static const String _cdnAyahBaseUrl =
      'https://cdn.islamic.network/quran/audio';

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

  /// Ambil daftar 114 surah dari alquran.cloud API.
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

  /// Ambil daftar qari/edisi audio, bisa difilter pake kode atau tipe tertentu.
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

  /// Ambil daftar ayat buat satu surah tertentu dari API.
  Future<List<AyahModel>> fetchSurahAyahs(int surahNumber) async {
    final uri = Uri.parse('$_baseUrl/surah/$surahNumber');
    log("uri: $uri");
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load ayahs');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final data = payload['data'] as Map<String, dynamic>;
    final ayahs = data['ayahs'] as List<dynamic>;

    log("data: $data");

    log("ayahs $ayahs");

    return ayahs
        .map((item) => AyahModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
