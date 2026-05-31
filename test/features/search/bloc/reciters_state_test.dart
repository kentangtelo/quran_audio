import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  group('RecitersState', () {
    const sampleReciters = [
      ReciterEditionModel(
        identifier: 'ar.alafasy',
        englishName: 'Mishary Rashid Alafasy',
        name: 'مشاري راشد العفاسي',
        language: 'ar',
        format: 'audio',
        type: 'versebyverse',
      ),
      ReciterEditionModel(
        identifier: 'ar.abdurrahmaansudais',
        englishName: 'Abdurrahmaan As-Sudais',
        name: 'عبدالرحمن السديس',
        language: 'ar',
        format: 'audio',
        type: 'versebyverse',
      ),
    ];

    test('RecitersInitial const instance', () {
      const state = RecitersInitial();

      expect(state, isA<RecitersState>());
    });

    test('RecitersLoading const instance', () {
      const state = RecitersLoading();

      expect(state, isA<RecitersState>());
    });

    test('RecitersLoaded stores reciter list correctly', () {
      const state = RecitersLoaded(sampleReciters);

      expect(state.reciters, sampleReciters);
      expect(state.reciters.length, 2);
      expect(state.reciters[0].identifier, 'ar.alafasy');
      expect(state.reciters[0].englishName, 'Mishary Rashid Alafasy');
      expect(state.reciters[1].identifier, 'ar.abdurrahmaansudais');
      expect(state.reciters[1].englishName, 'Abdurrahmaan As-Sudais');
      expect(state, isA<RecitersState>());
    });

    test('RecitersError stores message correctly', () {
      const state = RecitersError('Failed to fetch reciters');

      expect(state.message, 'Failed to fetch reciters');
      expect(state, isA<RecitersState>());
    });

    test('state polymorphism', () {
      const initial = RecitersInitial();
      const loading = RecitersLoading();
      const loaded = RecitersLoaded(sampleReciters);
      const error = RecitersError('Something went wrong');

      expect(initial, isA<RecitersState>());
      expect(loading, isA<RecitersState>());
      expect(loaded, isA<RecitersState>());
      expect(error, isA<RecitersState>());
    });
  });
}
