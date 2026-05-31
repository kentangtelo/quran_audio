import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/data/models/ayah_model.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('AyahModel', () {
    group('fromJson', () {
      test('creates correct model from valid JSON', () {
        final json = jsonDecode(AyahFixtures.ayah1Json) as Map<String, dynamic>;
        final ayah = AyahModel.fromJson(json);

        expect(ayah.number, 1);
        expect(ayah.numberInSurah, 1);
        expect(ayah.text, isNotEmpty);
      });

      test('handles missing numberInSurah with default 0', () {
        final json = <String, dynamic>{'number': 5, 'text': 'Test'};
        final ayah = AyahModel.fromJson(json);

        expect(ayah.number, 5);
        expect(ayah.numberInSurah, 0);
        expect(ayah.text, 'Test');
      });

      test('handles missing text with default empty string', () {
        final json = <String, dynamic>{'number': 10, 'numberInSurah': 3};
        final ayah = AyahModel.fromJson(json);

        expect(ayah.text, '');
      });

      test('handles null text field as empty string', () {
        final json = <String, dynamic>{
          'number': 10,
          'numberInSurah': 3,
          'text': null,
        };
        final ayah = AyahModel.fromJson(json);

        expect(ayah.text, '');
      });

      test('handles null numberInSurah as default 0', () {
        final json = <String, dynamic>{
          'number': 7,
          'numberInSurah': null,
          'text': 'Some text',
        };
        final ayah = AyahModel.fromJson(json);

        expect(ayah.numberInSurah, 0);
      });

      test('handles empty JSON with only required fields', () {
        final json = <String, dynamic>{'number': 1};
        final ayah = AyahModel.fromJson(json);

        expect(ayah.number, 1);
        expect(ayah.numberInSurah, 0);
        expect(ayah.text, '');
      });
    });

    group('equality', () {
      test('two AyahModels with same values are equal', () {
        final a = const AyahModel(number: 1, numberInSurah: 1, text: 'hello');
        final b = const AyahModel(number: 1, numberInSurah: 1, text: 'hello');

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
      });

      test('two AyahModels with different number are not equal', () {
        final a = const AyahModel(number: 1, numberInSurah: 1, text: 'hello');
        final b = const AyahModel(number: 2, numberInSurah: 1, text: 'hello');

        expect(a, isNot(equals(b)));
      });

      test('two AyahModels with different text are not equal', () {
        final a = const AyahModel(number: 1, numberInSurah: 1, text: 'hello');
        final b = const AyahModel(number: 1, numberInSurah: 1, text: 'bye');

        expect(a, isNot(equals(b)));
      });
    });

    group('fromJson with null/empty text', () {
      test('text defaults to empty string when key is absent', () {
        final json = <String, dynamic>{
          'number': 1,
          'numberInSurah': 1,
        };
        final ayah = AyahModel.fromJson(json);

        expect(ayah.text, '');
      });

      test('text is empty string when null', () {
        final json = <String, dynamic>{
          'number': 1,
          'numberInSurah': 1,
          'text': null,
        };
        final ayah = AyahModel.fromJson(json);

        expect(ayah.text, '');
      });
    });
  });
}
