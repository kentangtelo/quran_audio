import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/data/models/surah_model.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('SurahModel', () {
    group('fromJson', () {
      test('creates correct model from valid JSON', () {
        final json =
            jsonDecode(SurahFixtures.surah1Json) as Map<String, dynamic>;
        final surah = SurahModel.fromJson(json);

        expect(surah.number, 1);
        expect(surah.englishName, 'Al-Fatihah');
        expect(surah.englishNameTranslation, 'The Opening');
        expect(surah.numberOfAyahs, 7);
        expect(surah.name, isNotEmpty);
      });

      test('handles missing englishName with default empty string', () {
        final json = <String, dynamic>{
          'number': 5,
          'englishNameTranslation': 'Test',
          'numberOfAyahs': 10,
          'name': 'Name',
        };
        final surah = SurahModel.fromJson(json);

        expect(surah.englishName, '');
      });

      test('handles missing englishNameTranslation with default empty string',
          () {
        final json = <String, dynamic>{
          'number': 5,
          'englishName': 'Test',
          'numberOfAyahs': 10,
          'name': 'Name',
        };
        final surah = SurahModel.fromJson(json);

        expect(surah.englishNameTranslation, '');
      });

      test('handles missing numberOfAyahs with default 0', () {
        final json = <String, dynamic>{
          'number': 5,
          'englishName': 'Test',
          'englishNameTranslation': 'Translation',
          'name': 'Name',
        };
        final surah = SurahModel.fromJson(json);

        expect(surah.numberOfAyahs, 0);
      });

      test('handles missing name with default empty string', () {
        final json = <String, dynamic>{
          'number': 5,
          'englishName': 'Test',
          'englishNameTranslation': 'Translation',
          'numberOfAyahs': 10,
        };
        final surah = SurahModel.fromJson(json);

        expect(surah.name, '');
      });

      test('handles null fields with defaults', () {
        final json = <String, dynamic>{
          'number': 5,
          'englishName': null,
          'englishNameTranslation': null,
          'numberOfAyahs': null,
          'name': null,
        };
        final surah = SurahModel.fromJson(json);

        expect(surah.number, 5);
        expect(surah.englishName, '');
        expect(surah.englishNameTranslation, '');
        expect(surah.numberOfAyahs, 0);
        expect(surah.name, '');
      });
    });

    group('equality', () {
      test('two SurahModels with same values are equal', () {
        final a = const SurahModel(
          number: 1,
          englishName: 'Al-Fatihah',
          englishNameTranslation: 'The Opening',
          numberOfAyahs: 7,
          name: 'الفاتحة',
        );
        final b = const SurahModel(
          number: 1,
          englishName: 'Al-Fatihah',
          englishNameTranslation: 'The Opening',
          numberOfAyahs: 7,
          name: 'الفاتحة',
        );

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
      });

      test('two SurahModels with different number are not equal', () {
        final a = const SurahModel(
          number: 1,
          englishName: 'Al-Fatihah',
          englishNameTranslation: 'The Opening',
          numberOfAyahs: 7,
          name: 'الفاتحة',
        );
        final b = const SurahModel(
          number: 2,
          englishName: 'Al-Fatihah',
          englishNameTranslation: 'The Opening',
          numberOfAyahs: 7,
          name: 'الفاتحة',
        );

        expect(a, isNot(equals(b)));
      });

      test('two SurahModels with different name are not equal', () {
        final a = const SurahModel(
          number: 1,
          englishName: 'Al-Fatihah',
          englishNameTranslation: 'The Opening',
          numberOfAyahs: 7,
          name: 'الفاتحة',
        );
        final b = const SurahModel(
          number: 1,
          englishName: 'Al-Baqarah',
          englishNameTranslation: 'The Cow',
          numberOfAyahs: 286,
          name: 'البقرة',
        );

        expect(a, isNot(equals(b)));
      });
    });

    group('surah numbers range', () {
      test('all surah numbers from fixtures are within 1-114', () {
        final surahs = TestHelpers.mockSurahs;
        final models = surahs.map(SurahModel.fromJson).toList();

        for (final surah in models) {
          expect(surah.number, inInclusiveRange(1, 114));
        }
      });

      test('surah 1 fixture has valid number', () {
        final json =
            jsonDecode(SurahFixtures.surah1Json) as Map<String, dynamic>;
        final surah = SurahModel.fromJson(json);

        expect(surah.number, 1);
        expect(surah.number, inInclusiveRange(1, 114));
      });

      test('surah 114 fixture has valid number', () {
        final json =
            jsonDecode(SurahFixtures.surah114Json) as Map<String, dynamic>;
        final surah = SurahModel.fromJson(json);

        expect(surah.number, 114);
        expect(surah.number, inInclusiveRange(1, 114));
      });

      test('boundary values 1 and 114 are valid', () {
        final minSurah = SurahModel.fromJson(
          <String, dynamic>{
            'number': 1,
            'englishName': 'Min',
            'englishNameTranslation': 'Min',
            'numberOfAyahs': 1,
            'name': 'Min',
          },
        );
        final maxSurah = SurahModel.fromJson(
          <String, dynamic>{
            'number': 114,
            'englishName': 'Max',
            'englishNameTranslation': 'Max',
            'numberOfAyahs': 1,
            'name': 'Max',
          },
        );

        expect(minSurah.number, inInclusiveRange(1, 114));
        expect(maxSurah.number, inInclusiveRange(1, 114));
      });
    });
  });
}
