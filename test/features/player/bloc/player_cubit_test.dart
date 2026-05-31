import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import 'package:quran_music/src/core/audio/audio_player_handler.dart';
import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/data/models/ayah_model.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';

class MockAudioPlayerHandler extends Mock implements AudioPlayerHandler {}

class MockAudioPlayer extends Mock implements ja.AudioPlayer {}

class MockQuranApiClient extends Mock implements QuranApiClient {}

void main() {
  late MockAudioPlayerHandler mockHandler;
  late MockAudioPlayer mockPlayer;
  late MockQuranApiClient mockClient;

  late StreamController<ja.PlayerState> playerStateController;
  late StreamController<Duration> positionController;
  late StreamController<Duration?> durationController;
  late StreamController<int?> currentIndexController;

  late BehaviorSubject<List<MediaItem>> queueSubject;
  late BehaviorSubject<MediaItem?> mediaItemSubject;

  setUpAll(() {
    registerFallbackValue(
      ja.AudioSource.uri(Uri.parse('https://example.com/fallback.mp3')),
    );
    registerFallbackValue(Duration.zero);
    registerFallbackValue(0);
    registerFallbackValue(false);
    registerFallbackValue(ja.LoopMode.off);
    registerFallbackValue(<MediaItem>[]);
  });

  setUp(() {
    mockHandler = MockAudioPlayerHandler();
    mockPlayer = MockAudioPlayer();
    mockClient = MockQuranApiClient();

    playerStateController = StreamController<ja.PlayerState>();
    positionController = StreamController<Duration>();
    durationController = StreamController<Duration?>();
    currentIndexController = StreamController<int?>();

    queueSubject = BehaviorSubject<List<MediaItem>>.seeded([]);
    mediaItemSubject = BehaviorSubject<MediaItem?>();

    when(() => mockPlayer.playerStateStream)
        .thenAnswer((_) => playerStateController.stream);
    when(() => mockPlayer.positionStream)
        .thenAnswer((_) => positionController.stream);
    when(() => mockPlayer.durationStream)
        .thenAnswer((_) => durationController.stream);
    when(() => mockPlayer.currentIndexStream)
        .thenAnswer((_) => currentIndexController.stream);

    when(() => mockPlayer.playing).thenReturn(false);
    when(() => mockPlayer.hasNext).thenReturn(true);
    when(() => mockPlayer.hasPrevious).thenReturn(true);

    when(() => mockPlayer.play()).thenAnswer((_) async {});
    when(() => mockPlayer.pause()).thenAnswer((_) async {});
    when(() => mockPlayer.stop()).thenAnswer((_) async {});
    when(() => mockPlayer.dispose()).thenAnswer((_) async {});
    when(() => mockPlayer.setAudioSource(any<ja.AudioSource>()))
        .thenAnswer((_) async => null);
    when(() => mockPlayer.seekToNext()).thenAnswer((_) async {});
    when(() => mockPlayer.seekToPrevious()).thenAnswer((_) async {});
    when(() => mockPlayer.setLoopMode(any<ja.LoopMode>()))
        .thenAnswer((_) async {});
    when(() => mockPlayer.setShuffleModeEnabled(any<bool>()))
        .thenAnswer((_) async {});
    when(() =>
        mockPlayer.seek(any<Duration?>(), index: any<int?>(named: 'index')))
        .thenAnswer((_) async {});

    when(() => mockHandler.queue).thenAnswer((_) => queueSubject);
    when(() => mockHandler.mediaItem).thenAnswer((_) => mediaItemSubject);
  });

  tearDown(() {
    playerStateController.close();
    positionController.close();
    durationController.close();
    currentIndexController.close();
    queueSubject.close();
    mediaItemSubject.close();
  });

  List<AyahModel> _testAyahs() => const [
        AyahModel(number: 1, numberInSurah: 1, text: 'Ayah 1'),
        AyahModel(number: 2, numberInSurah: 2, text: 'Ayah 2'),
      ];

  group('PlayerCubit', () {
    test('initial state is PlayerState.initial()', () {
      final cubit = PlayerCubit(mockHandler, mockPlayer, mockClient);
      expect(cubit.state, PlayerState.initial());
      cubit.close();
    });

    blocTest<PlayerCubit, PlayerState>(
      'setReciter emits state with reciter code and name',
      build: () => PlayerCubit(mockHandler, mockPlayer, mockClient),
      act: (cubit) =>
          cubit.setReciter(reciterCode: 'ar.alafasy', reciterName: 'Alafasy'),
      expect: () => [
        predicate<PlayerState>(
          (s) => s.reciterCode == 'ar.alafasy' && s.reciterName == 'Alafasy',
        ),
      ],
    );

    blocTest<PlayerCubit, PlayerState>(
      'clearError does not emit when errorMessage is already null',
      build: () => PlayerCubit(mockHandler, mockPlayer, mockClient),
      act: (cubit) => cubit.clearError(),
      expect: () => [],
    );

    blocTest<PlayerCubit, PlayerState>(
      'clearError emits state with null errorMessage when there IS an error',
      build: () {
        when(() => mockClient.fetchSurahAyahs(1))
            .thenThrow(Exception('403 Forbidden'));
        return PlayerCubit(mockHandler, mockPlayer, mockClient);
      },
      act: (cubit) async {
        await cubit.loadSurah(
          surahNumber: 1,
          surahName: 'Al-Fatihah',
          reciterCode: 'ar.alafasy',
          reciterName: 'Alafasy',
        );
        cubit.clearError();
      },
      expect: () => [
        predicate<PlayerState>((s) => s.isLoading),
        predicate<PlayerState>((s) => s.errorMessage == 'Access denied'),
        predicate<PlayerState>((s) => s.errorMessage == null),
      ],
    );

    blocTest<PlayerCubit, PlayerState>(
      'loadSurah emits isLoading:true then loads successfully',
      build: () {
        when(() => mockClient.fetchSurahAyahs(1))
            .thenAnswer((_) async => _testAyahs());
        return PlayerCubit(mockHandler, mockPlayer, mockClient);
      },
      act: (cubit) => cubit.loadSurah(
        surahNumber: 1,
        surahName: 'Al-Fatihah',
        reciterCode: 'ar.alafasy',
        reciterName: 'Alafasy',
      ),
      expect: () => [
        predicate<PlayerState>((s) => s.isLoading),
        predicate<PlayerState>((s) => s.totalAyahs == 2),
      ],
    );

    blocTest<PlayerCubit, PlayerState>(
      'loadSurah emits error on API failure with Access denied',
      build: () {
        when(() => mockClient.fetchSurahAyahs(1))
            .thenThrow(Exception('403 Forbidden'));
        return PlayerCubit(mockHandler, mockPlayer, mockClient);
      },
      act: (cubit) => cubit.loadSurah(
        surahNumber: 1,
        surahName: 'Al-Fatihah',
        reciterCode: 'ar.alafasy',
        reciterName: 'Alafasy',
      ),
      expect: () => [
        predicate<PlayerState>((s) => s.isLoading),
        predicate<PlayerState>((s) => s.errorMessage == 'Access denied'),
      ],
    );

    blocTest<PlayerCubit, PlayerState>(
      'loadSurah emits error with generic message on failure',
      build: () {
        when(() => mockClient.fetchSurahAyahs(1))
            .thenThrow(Exception('Unknown error'));
        return PlayerCubit(mockHandler, mockPlayer, mockClient);
      },
      act: (cubit) => cubit.loadSurah(
        surahNumber: 1,
        surahName: 'Al-Fatihah',
        reciterCode: 'ar.alafasy',
        reciterName: 'Alafasy',
      ),
      expect: () => [
        predicate<PlayerState>((s) => s.isLoading),
        predicate<PlayerState>(
            (s) => s.errorMessage == 'Failed to load audio.'),
      ],
    );

    blocTest<PlayerCubit, PlayerState>(
      'setSurahNames updates map -- verified via playNext with fallback',
      build: () {
        when(() => mockClient.fetchSurahAyahs(2))
            .thenAnswer((_) async => _testAyahs());
        return PlayerCubit(mockHandler, mockPlayer, mockClient);
      },
      act: (cubit) async {
        cubit.setSurahNames({2: 'Custom Surah 2'});
        when(() => mockPlayer.hasNext).thenReturn(false);
        await cubit.playNext(
          defaultSurahNumber: 1,
          defaultReciterCode: 'ar.alafasy',
          defaultReciterName: 'Alafasy',
        );
      },
      expect: () => [
        predicate<PlayerState>(
            (s) => s.isLoading && s.surahName == 'Custom Surah 2'),
        predicate<PlayerState>(
            (s) => s.totalAyahs == 2 && s.surahName == 'Custom Surah 2'),
      ],
    );

    test('emitter pattern: states emitted in order from stream listeners',
        () async {
      final cubit = PlayerCubit(mockHandler, mockPlayer, mockClient);
      final states = <PlayerState>[];
      final sub = cubit.stream.listen(states.add);

      playerStateController
          .add(ja.PlayerState(true, ja.ProcessingState.loading));

      await Future<void>.delayed(Duration.zero);

      expect(states.length, 1);
      expect(states.first.isLoading, isTrue);
      expect(states.first.isPlaying, isTrue);

      await sub.cancel();
      await cubit.close();
    });
  });
}
