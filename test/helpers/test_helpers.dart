/// Test helper utilities providing mock HTTP responses and common test data
/// for the Quran Music application test suite.
library;

import 'dart:convert';

/// Pre-built JSON response bodies matching the alquran.cloud API schema.
///
/// Each constant is a raw JSON string that can be injected into a mock
/// [http.Client] to simulate real API responses without network access.
class TestHelpers {
  TestHelpers._();

  /// HTTP 200 response containing the full list of 114 surahs.
  static const String mockSurahsResponseBody =
      '{"code":200,"status":"OK","data":[' +
          SurahFixtures.surah1Json +
          ',' +
          SurahFixtures.surah2Json +
          ',' +
          SurahFixtures.surah114Json +
          ']}';

  /// HTTP 200 response containing reciter edition entries.
  static const String mockRecitersResponseBody =
      '{"code":200,"status":"OK","data":[' +
          ReciterFixtures.alafasyJson +
          ',' +
          ReciterFixtures.sudaisJson +
          ']}';

  /// HTTP 200 response with ayahs for Surah 1 (Al-Fatihah).
  static const String mockAyahsResponseBody =
      '{"code":200,"status":"OK","data":{"number":1,'
      '"name":"\u0627\u0644\u0641\u0627\u062a\u062d\u0629",'
      '"englishName":"Al-Fatihah","englishNameTranslation":"The Opening",'
      '"revelationType":"Meccan","ayahs":[' +
          AyahFixtures.ayah1Json +
          ',' +
          AyahFixtures.ayah2Json +
          ',' +
          AyahFixtures.ayah7Json +
          ']}}';

  /// Parsed surah list from [mockSurahsResponseBody].
  static List<Map<String, dynamic>> get mockSurahs {
    final payload = jsonDecode(mockSurahsResponseBody) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(payload['data'] as List);
  }

  /// Parsed reciter list from [mockRecitersResponseBody].
  static List<Map<String, dynamic>> get mockReciters {
    final payload =
        jsonDecode(mockRecitersResponseBody) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(payload['data'] as List);
  }

  /// Parsed ayah list from [mockAyahsResponseBody].
  static List<Map<String, dynamic>> get mockAyahs {
    final payload =
        jsonDecode(mockAyahsResponseBody) as Map<String, dynamic>;
    final data = payload['data'] as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['ayahs'] as List);
  }
}

/// Minimal JSON fixtures for Surah entities used in tests.
abstract class SurahFixtures {
  SurahFixtures._();

  static const String surah1Json =
      '{"number":1,"name":"\u0627\u0644\u0641\u0627\u062a\u062d\u0629",'
      '"englishName":"Al-Fatihah","englishNameTranslation":"The Opening",'
      '"revelationType":"Meccan","numberOfAyahs":7}';

  static const String surah2Json =
      '{"number":2,"name":"\u0627\u0644\u0628\u0642\u0631\u0629",'
      '"englishName":"Al-Baqarah","englishNameTranslation":"The Cow",'
      '"revelationType":"Medinan","numberOfAyahs":286}';

  static const String surah114Json =
      '{"number":114,"name":"\u0627\u0644\u0646\u0627\u0633",'
      '"englishName":"An-Nas","englishNameTranslation":"Mankind",'
      '"revelationType":"Meccan","numberOfAyahs":6}';
}

/// Minimal JSON fixtures for Reciter/Edition entities used in tests.
abstract class ReciterFixtures {
  ReciterFixtures._();

  static const String alafasyJson =
      '{"identifier":"ar.alafasy","name":"\u0645\u0634\u0627\u0631\u064a '
      '\u0631\u0627\u0634\u062f \u0627\u0644\u0639\u0641\u0627\u0633\u064a",'
      '"englishName":"Mishary Rashid Alafasy","language":"ar",'
      '"format":"audio","type":"versebyverse"}';

  static const String sudaisJson =
      '{"identifier":"ar.abdurrahmaansudais",'
      '"name":"\u0639\u0628\u062f\u0627\u0644\u0631\u062d\u0645\u0646 '
      '\u0627\u0644\u0633\u062f\u064a\u0633","englishName":"Abdurrahmaan '
      'As-Sudais","language":"ar","format":"audio","type":"versebyverse"}';
}

/// Minimal JSON fixtures for Ayah entities used in tests.
abstract class AyahFixtures {
  AyahFixtures._();

  static const String ayah1Json =
      '{"number":1,"text":"\u0628\u0650\u0633\u0652\u0645\u0650 '
      '\u0671\u0644\u0644\u064e\u0651\u0647\u0650 \u0671\u0644\u0631\u064e\u0651'
      '\u062d\u0652\u0645\u064e\u0670\u0646\u0650 \u0671\u0644\u0631\u064e\u0651'
      '\u062d\u0650\u064a\u0645\u0650","numberInSurah":1}';

  static const String ayah2Json =
      '{"number":2,"text":"\u0671\u0644\u0652\u062d\u064e\u0645\u0652\u062f\u064f '
      '\u0644\u0650\u0644\u064e\u0651\u0647\u0650 \u0631\u064e\u0628\u0650\u0651 '
      '\u0671\u0644\u0652\u0639\u064e\u0670\u0644\u064e\u0645\u0650\u064a\u0646\u064e",'
      '"numberInSurah":2}';

  static const String ayah7Json =
      '{"number":7,"text":"\u0635\u0650\u0631\u064e\u0670\u0637\u064e '
      '\u0671\u0644\u064e\u0651\u0630\u0650\u064a\u0646\u064e '
      '\u0623\u064e\u0646\u0652\u0639\u064e\u0645\u0652\u062a\u064e '
      '\u0639\u064e\u0644\u064e\u064a\u0652\u0647\u0650\u0645\u0652",'
      '"numberInSurah":7}';
}
