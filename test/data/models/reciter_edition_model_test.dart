import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('ReciterEditionModel', () {
    group('fromJson', () {
      test('creates correct model from valid JSON', () {
        final json =
            jsonDecode(ReciterFixtures.alafasyJson) as Map<String, dynamic>;
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.identifier, 'ar.alafasy');
        expect(reciter.englishName, 'Mishary Rashid Alafasy');
        expect(reciter.name, isNotEmpty);
        expect(reciter.language, 'ar');
        expect(reciter.format, 'audio');
        expect(reciter.type, 'versebyverse');
      });

      test('creates correct model from second fixture', () {
        final json =
            jsonDecode(ReciterFixtures.sudaisJson) as Map<String, dynamic>;
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.identifier, 'ar.abdurrahmaansudais');
        expect(reciter.englishName, 'Abdurrahmaan As-Sudais');
        expect(reciter.language, 'ar');
        expect(reciter.format, 'audio');
        expect(reciter.type, 'versebyverse');
      });

      test('handles missing identifier with default empty string', () {
        final json = <String, dynamic>{
          'englishName': 'Test',
          'name': 'Name',
          'language': 'en',
          'format': 'audio',
          'type': 'versebyverse',
        };
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.identifier, '');
      });

      test('handles missing englishName with default empty string', () {
        final json = <String, dynamic>{
          'identifier': 'test.id',
          'name': 'Name',
          'language': 'en',
          'format': 'audio',
          'type': 'versebyverse',
        };
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.englishName, '');
      });

      test('handles missing name with default empty string', () {
        final json = <String, dynamic>{
          'identifier': 'test.id',
          'englishName': 'Test',
          'language': 'en',
          'format': 'audio',
          'type': 'versebyverse',
        };
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.name, '');
      });

      test('handles missing language with default empty string', () {
        final json = <String, dynamic>{
          'identifier': 'test.id',
          'englishName': 'Test',
          'name': 'Name',
          'format': 'audio',
          'type': 'versebyverse',
        };
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.language, '');
      });

      test('handles missing format with default empty string', () {
        final json = <String, dynamic>{
          'identifier': 'test.id',
          'englishName': 'Test',
          'name': 'Name',
          'language': 'en',
          'type': 'versebyverse',
        };
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.format, '');
      });

      test('handles missing type with default empty string', () {
        final json = <String, dynamic>{
          'identifier': 'test.id',
          'englishName': 'Test',
          'name': 'Name',
          'language': 'en',
          'format': 'audio',
        };
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.type, '');
      });

      test('handles all null fields with defaults', () {
        final json = <String, dynamic>{
          'identifier': null,
          'englishName': null,
          'name': null,
          'language': null,
          'format': null,
          'type': null,
        };
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.identifier, '');
        expect(reciter.englishName, '');
        expect(reciter.name, '');
        expect(reciter.language, '');
        expect(reciter.format, '');
        expect(reciter.type, '');
      });
    });

    group('equality', () {
      test('two ReciterEditionModels with same values are equal', () {
        final a = const ReciterEditionModel(
          identifier: 'ar.alafasy',
          englishName: 'Mishary Rashid Alafasy',
          name: 'مشاري راشد العفاسي',
          language: 'ar',
          format: 'audio',
          type: 'versebyverse',
        );
        final b = const ReciterEditionModel(
          identifier: 'ar.alafasy',
          englishName: 'Mishary Rashid Alafasy',
          name: 'مشاري راشد العفاسي',
          language: 'ar',
          format: 'audio',
          type: 'versebyverse',
        );

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
      });

      test('two ReciterEditionModels with different identifier are not equal',
          () {
        final a = const ReciterEditionModel(
          identifier: 'ar.alafasy',
          englishName: 'Mishary Rashid Alafasy',
          name: 'مشاري راشد العفاسي',
          language: 'ar',
          format: 'audio',
          type: 'versebyverse',
        );
        final b = const ReciterEditionModel(
          identifier: 'ar.sudais',
          englishName: 'Mishary Rashid Alafasy',
          name: 'مشاري راشد العفاسي',
          language: 'ar',
          format: 'audio',
          type: 'versebyverse',
        );

        expect(a, isNot(equals(b)));
      });

      test('two ReciterEditionModels with different language are not equal',
          () {
        final a = const ReciterEditionModel(
          identifier: 'ar.alafasy',
          englishName: 'Test',
          name: 'Test',
          language: 'ar',
          format: 'audio',
          type: 'versebyverse',
        );
        final b = const ReciterEditionModel(
          identifier: 'ar.alafasy',
          englishName: 'Test',
          name: 'Test',
          language: 'en',
          format: 'audio',
          type: 'versebyverse',
        );

        expect(a, isNot(equals(b)));
      });
    });

    group('identifier field', () {
      test('is not null or empty from valid fixture', () {
        final json =
            jsonDecode(ReciterFixtures.alafasyJson) as Map<String, dynamic>;
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.identifier, isNotNull);
        expect(reciter.identifier, isNotEmpty);
      });

      test('is not null or empty from second valid fixture', () {
        final json =
            jsonDecode(ReciterFixtures.sudaisJson) as Map<String, dynamic>;
        final reciter = ReciterEditionModel.fromJson(json);

        expect(reciter.identifier, isNotNull);
        expect(reciter.identifier, isNotEmpty);
      });
    });
  });
}
