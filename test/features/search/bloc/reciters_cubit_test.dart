import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/features/search/bloc/reciters_cubit.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';

class MockQuranApiClient extends Mock implements QuranApiClient {}

void main() {
  late MockQuranApiClient mockClient;

  setUp(() {
    mockClient = MockQuranApiClient();
  });

  List<ReciterEditionModel> _testReciters() => const [
        ReciterEditionModel(
          identifier: 'ar.alafasy',
          englishName: 'Mishary Rashid Alafasy',
          name: '',
          language: 'ar',
          format: 'audio',
          type: 'versebyverse',
        ),
        ReciterEditionModel(
          identifier: 'ar.abdurrahmaansudais',
          englishName: 'Abdurrahmaan As-Sudais',
          name: '',
          language: 'ar',
          format: 'audio',
          type: 'versebyverse',
        ),
      ];

  group('RecitersCubit', () {
    test('initial state is RecitersInitial', () {
      final cubit = RecitersCubit(mockClient);
      expect(cubit.state, isA<RecitersInitial>());
    });

    blocTest<RecitersCubit, RecitersState>(
      'load emits RecitersLoading then RecitersLoaded on success',
      build: () {
        when(() => mockClient.fetchReciters(
              allowedCodes: any(named: 'allowedCodes'),
              requiredType: any(named: 'requiredType'),
              requiredFormat: any(named: 'requiredFormat'),
            )).thenAnswer((_) async => _testReciters());
        return RecitersCubit(mockClient);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<RecitersLoading>(),
        isA<RecitersLoaded>(),
      ],
    );

    blocTest<RecitersCubit, RecitersState>(
      'load emits RecitersLoading then RecitersError on failure',
      build: () {
        when(() => mockClient.fetchReciters(
              allowedCodes: any(named: 'allowedCodes'),
              requiredType: any(named: 'requiredType'),
              requiredFormat: any(named: 'requiredFormat'),
            )).thenThrow(Exception('Network error'));
        return RecitersCubit(mockClient);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<RecitersLoading>(),
        isA<RecitersError>(),
      ],
    );
  });
}
