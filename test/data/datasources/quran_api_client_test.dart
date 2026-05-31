import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/data/models/ayah_model.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/data/models/surah_model.dart';

import '../../helpers/test_helpers.dart';

class MockClient extends Mock implements http.Client {}

void main() {
  late MockClient mockClient;
  late QuranApiClient apiClient;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  setUp(() {
    mockClient = MockClient();
    apiClient = QuranApiClient(client: mockClient);
  });

  group('fetchSurahs', () {
    test('returns list of SurahModel on 200 response', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(
          utf8.encode(TestHelpers.mockSurahsResponseBody),
          200,
        ),
      );

      final result = await apiClient.fetchSurahs();

      expect(result, isA<List<SurahModel>>());
      expect(result.length, 3);
      expect(result[0], isA<SurahModel>());
    });

    test('throws Exception on non-200 response', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(utf8.encode('Not Found'), 404),
      );

      expect(
        () => apiClient.fetchSurahs(),
        throwsA(isA<Exception>()),
      );
    });

    test('returns correct number of surahs (114)', () async {
      final surahs114 = List.generate(114, (i) {
        final num = i + 1;
        return {
          'number': num,
          'name': '\u0633\u0648\u0631\u0629 $num',
          'englishName': 'Surah $num',
          'englishNameTranslation': 'Translation $num',
          'revelationType': 'Meccan',
          'numberOfAyahs': 7,
        };
      });
      final responseBody =
          jsonEncode({'code': 200, 'status': 'OK', 'data': surahs114});

      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(utf8.encode(responseBody), 200),
      );

      final result = await apiClient.fetchSurahs();

      expect(result.length, 114);
    });

    test('first surah is Al-Fatihah, last is An-Nas', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(
          utf8.encode(TestHelpers.mockSurahsResponseBody),
          200,
        ),
      );

      final result = await apiClient.fetchSurahs();

      expect(result.first.englishName, 'Al-Fatihah');
      expect(result.last.englishName, 'An-Nas');
    });
  });

  group('fetchReciters', () {
    test('returns filtered list with allowed codes', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(
          utf8.encode(TestHelpers.mockRecitersResponseBody),
          200,
        ),
      );

      final result = await apiClient.fetchReciters(
        allowedCodes: ['ar.alafasy'],
      );

      expect(result.length, 1);
      expect(result.first.identifier, 'ar.alafasy');
    });

    test('returns all when allowedCodes is null', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(
          utf8.encode(TestHelpers.mockRecitersResponseBody),
          200,
        ),
      );

      final result = await apiClient.fetchReciters();

      expect(result.length, 2);
    });

    test('returns all when allowedCodes is empty', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(
          utf8.encode(TestHelpers.mockRecitersResponseBody),
          200,
        ),
      );

      final result = await apiClient.fetchReciters(allowedCodes: []);

      expect(result.length, 2);
    });

    test('filters by type when requiredType is specified', () async {
      final responseBody = jsonEncode({
        'code': 200,
        'status': 'OK',
        'data': [
          {
            'identifier': 'ar.alafasy',
            'name': '\u0645\u0634\u0627\u0631\u064a '
                '\u0631\u0627\u0634\u062f \u0627\u0644\u0639\u0641\u0627\u0633\u064a',
            'englishName': 'Mishary Rashid Alafasy',
            'language': 'ar',
            'format': 'audio',
            'type': 'versebyverse',
          },
          {
            'identifier': 'ar.sudais',
            'name': '\u0639\u0628\u062f\u0627\u0644\u0631\u062d\u0645\u0646 '
                '\u0627\u0644\u0633\u062f\u064a\u0633',
            'englishName': 'Abdurrahmaan As-Sudais',
            'language': 'ar',
            'format': 'audio',
            'type': 'mujawwad',
          },
        ],
      });

      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(utf8.encode(responseBody), 200),
      );

      final result = await apiClient.fetchReciters(
        requiredType: 'versebyverse',
      );

      expect(result.length, 1);
      expect(result.first.identifier, 'ar.alafasy');
    });

    test('throws Exception on non-200 response', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(utf8.encode('Server Error'), 500),
      );

      expect(
        () => apiClient.fetchReciters(),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('fetchSurahAyahs', () {
    test('returns list of AyahModel on 200 response', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(
          utf8.encode(TestHelpers.mockAyahsResponseBody),
          200,
        ),
      );

      final result = await apiClient.fetchSurahAyahs(1);

      expect(result, isA<List<AyahModel>>());
      expect(result.length, 3);
      expect(result[0], isA<AyahModel>());
    });

    test('throws Exception on non-200 response', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(utf8.encode('Not Found'), 404),
      );

      expect(
        () => apiClient.fetchSurahAyahs(1),
        throwsA(isA<Exception>()),
      );
    });

    test('contains correct ayah count for Surah 1 (7 ayahs)', () async {
      final ayahs = List.generate(7, (i) {
        final num = i + 1;
        return {
          'number': num,
          'text': 'Ayah $num',
          'numberInSurah': num,
          'juz': 1,
          'manzil': 1,
          'page': 1,
          'ruku': 1,
          'hizbQuarter': 1,
          'sajda': false,
        };
      });
      final responseBody = jsonEncode({
        'code': 200,
        'status': 'OK',
        'data': {
          'number': 1,
          'name': 'الفاتحة',
          'englishName': 'Al-Fatihah',
          'englishNameTranslation': 'The Opening',
          'revelationType': 'Meccan',
          'ayahs': ayahs,
        },
      });

      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response.bytes(utf8.encode(responseBody), 200),
      );

      final result = await apiClient.fetchSurahAyahs(1);

      expect(result.length, 7);
      expect(result.first.numberInSurah, 1);
      expect(result.last.numberInSurah, 7);
    });
  });

  group('buildSurahAudioUrl', () {
    test('returns correct URL format with surah number, reciter code, bitrate',
        () {
      const surahNumber = 1;
      const reciterCode = 'ar.alafasy';
      const bitrate = 128;

      final url = QuranApiClient.buildSurahAudioUrl(
        surahNumber: surahNumber,
        reciterCode: reciterCode,
        bitrate: bitrate,
      );

      expect(
        url,
        'https://cdn.islamic.network/quran/audio-surah/'
        '$bitrate/$reciterCode/$surahNumber.mp3',
      );
    });
  });

  group('buildAyahAudioUrl', () {
    test('returns correct URL format with ayah number, reciter code, bitrate',
        () {
      const ayahNumber = 1;
      const reciterCode = 'ar.alafasy';
      const bitrate = 128;

      final url = QuranApiClient.buildAyahAudioUrl(
        ayahNumber: ayahNumber,
        reciterCode: reciterCode,
        bitrate: bitrate,
      );

      expect(
        url,
        'https://cdn.islamic.network/quran/audio/'
        '$bitrate/$reciterCode/$ayahNumber.mp3',
      );
    });
  });
}
