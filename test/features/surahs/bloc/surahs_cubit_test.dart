import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_cubit.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';

class MockQuranApiClient extends Mock implements QuranApiClient {}

void main() {
  late MockQuranApiClient mockClient;

  setUp(() {
    mockClient = MockQuranApiClient();
  });

  List<SurahModel> _testSurahs() => const [
        SurahModel(
          number: 1,
          englishName: 'Al-Fatihah',
          englishNameTranslation: 'The Opening',
          numberOfAyahs: 7,
          name: '',
        ),
        SurahModel(
          number: 2,
          englishName: 'Al-Baqarah',
          englishNameTranslation: 'The Cow',
          numberOfAyahs: 286,
          name: '',
        ),
        SurahModel(
          number: 114,
          englishName: 'An-Nas',
          englishNameTranslation: 'Mankind',
          numberOfAyahs: 6,
          name: '',
        ),
      ];

  group('SurahsCubit', () {
    test('initial state is SurahsInitial', () {
      final cubit = SurahsCubit(mockClient);
      expect(cubit.state, isA<SurahsInitial>());
    });

    blocTest<SurahsCubit, SurahsState>(
      'load emits SurahsLoading then SurahsLoaded on success',
      build: () {
        when(() => mockClient.fetchSurahs())
            .thenAnswer((_) async => _testSurahs());
        return SurahsCubit(mockClient);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SurahsLoading>(),
        isA<SurahsLoaded>(),
      ],
    );

    blocTest<SurahsCubit, SurahsState>(
      'load emits SurahsLoading then SurahsError on failure',
      build: () {
        when(() => mockClient.fetchSurahs())
            .thenThrow(Exception('Network error'));
        return SurahsCubit(mockClient);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SurahsLoading>(),
        isA<SurahsError>(),
      ],
    );
  });
}
