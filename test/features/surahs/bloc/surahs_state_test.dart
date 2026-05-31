import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  group('SurahsState', () {
    const sampleSurahs = [
      SurahModel(
        number: 1,
        englishName: 'Al-Fatihah',
        englishNameTranslation: 'The Opening',
        numberOfAyahs: 7,
        name: 'الفاتحة',
      ),
      SurahModel(
        number: 2,
        englishName: 'Al-Baqarah',
        englishNameTranslation: 'The Cow',
        numberOfAyahs: 286,
        name: 'البقرة',
      ),
    ];

    test('SurahsInitial const instance', () {
      const state = SurahsInitial();

      expect(state, isA<SurahsState>());
    });

    test('SurahsLoading const instance', () {
      const state = SurahsLoading();

      expect(state, isA<SurahsState>());
    });

    test('SurahsLoaded stores surah list correctly', () {
      const state = SurahsLoaded(sampleSurahs);

      expect(state.surahs, sampleSurahs);
      expect(state.surahs.length, 2);
      expect(state.surahs[0].number, 1);
      expect(state.surahs[0].englishName, 'Al-Fatihah');
      expect(state.surahs[1].number, 2);
      expect(state.surahs[1].englishName, 'Al-Baqarah');
      expect(state, isA<SurahsState>());
    });

    test('SurahsError stores message correctly', () {
      const state = SurahsError('Network error');

      expect(state.message, 'Network error');
      expect(state, isA<SurahsState>());
    });

    test('state polymorphism', () {
      const initial = SurahsInitial();
      const loading = SurahsLoading();
      const loaded = SurahsLoaded(sampleSurahs);
      const error = SurahsError('Something went wrong');

      expect(initial, isA<SurahsState>());
      expect(loading, isA<SurahsState>());
      expect(loaded, isA<SurahsState>());
      expect(error, isA<SurahsState>());
    });
  });
}
