import 'package:flutter_test/flutter_test.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';

void main() {
  group('PlayerState', () {
    test('initial() factory creates correct default state', () {
      final state = PlayerState.initial();

      expect(state.isLoading, isFalse);
      expect(state.isPlaying, isFalse);
      expect(state.position, Duration.zero);
      expect(state.duration, Duration.zero);
      expect(state.surahNumber, isNull);
      expect(state.surahName, isNull);
      expect(state.ayahNumberInSurah, isNull);
      expect(state.totalAyahs, isNull);
      expect(state.reciterCode, isNull);
      expect(state.reciterName, isNull);
      expect(state.errorMessage, isNull);
    });

    test('copyWith updates individual fields while preserving others', () {
      final state = PlayerState(
        isLoading: false,
        isPlaying: true,
        position: const Duration(seconds: 30),
        duration: const Duration(minutes: 3),
        surahNumber: 1,
        surahName: 'Al-Fatihah',
        ayahNumberInSurah: 1,
        totalAyahs: 7,
        reciterCode: 'ar.alafasy',
        reciterName: 'Mishary Alafasy',
        errorMessage: null,
      );

      final updated = state.copyWith(
        isLoading: true,
        position: const Duration(seconds: 60),
        surahNumber: 2,
      );

      expect(updated.isLoading, isTrue);
      expect(updated.isPlaying, isTrue);
      expect(updated.position, const Duration(seconds: 60));
      expect(updated.duration, const Duration(minutes: 3));
      expect(updated.surahNumber, 2);
      expect(updated.surahName, 'Al-Fatihah');
      expect(updated.ayahNumberInSurah, 1);
      expect(updated.totalAyahs, 7);
      expect(updated.reciterCode, 'ar.alafasy');
      expect(updated.reciterName, 'Mishary Alafasy');
      expect(updated.errorMessage, isNull);
    });

    test('copyWith with no arguments returns same values', () {
      final state = PlayerState(
        isLoading: false,
        isPlaying: true,
        position: const Duration(seconds: 10),
        duration: const Duration(minutes: 2),
        surahNumber: 114,
        surahName: 'An-Nas',
        ayahNumberInSurah: 3,
        totalAyahs: 6,
        reciterCode: 'ar.sudais',
        reciterName: 'Abdurrahmaan As-Sudais',
        errorMessage: null,
      );

      final unchanged = state.copyWith();

      expect(unchanged.isLoading, state.isLoading);
      expect(unchanged.isPlaying, state.isPlaying);
      expect(unchanged.position, state.position);
      expect(unchanged.duration, state.duration);
      expect(unchanged.surahNumber, state.surahNumber);
      expect(unchanged.surahName, state.surahName);
      expect(unchanged.ayahNumberInSurah, state.ayahNumberInSurah);
      expect(unchanged.totalAyahs, state.totalAyahs);
      expect(unchanged.reciterCode, state.reciterCode);
      expect(unchanged.reciterName, state.reciterName);
      expect(unchanged.errorMessage, state.errorMessage);
    });

    test('copyWith sets errorMessage to null explicitly', () {
      final state = PlayerState(
        isLoading: false,
        isPlaying: false,
        position: Duration.zero,
        duration: Duration.zero,
        errorMessage: 'An error occurred',
      );

      final updated = state.copyWith(errorMessage: null);

      expect(updated.errorMessage, isNull);
    });

    test('const constructor creates equal instances with same values', () {
      const a = PlayerState(
        isLoading: false,
        isPlaying: false,
        position: Duration.zero,
        duration: Duration.zero,
      );
      const b = PlayerState(
        isLoading: false,
        isPlaying: false,
        position: Duration.zero,
        duration: Duration.zero,
      );

      expect(a == b, isTrue);
      expect(identical(a, b), isTrue);
    });
  });
}
