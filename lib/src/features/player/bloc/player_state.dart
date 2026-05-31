///
class PlayerState {
  final bool isLoading;

  final bool isPlaying;

  final Duration position;

  final Duration duration;

  final int? surahNumber;

  final String? surahName;

  final int? ayahNumberInSurah;

  final int? totalAyahs;

  final String? reciterCode;

  final String? reciterName;

  final String? errorMessage;

  const PlayerState({
    required this.isLoading,
    required this.isPlaying,
    required this.position,
    required this.duration,
    this.surahNumber,
    this.surahName,
    this.ayahNumberInSurah,
    this.totalAyahs,
    this.reciterCode,
    this.reciterName,
    this.errorMessage,
  });

  factory PlayerState.initial() {
    return const PlayerState(
      isLoading: false,
      isPlaying: false,
      position: Duration.zero,
      duration: Duration.zero,
    );
  }

  ///
  PlayerState copyWith({
    bool? isLoading,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    int? surahNumber,
    String? surahName,
    int? ayahNumberInSurah,
    int? totalAyahs,
    String? reciterCode,
    String? reciterName,
    String? errorMessage,
  }) {
    return PlayerState(
      isLoading: isLoading ?? this.isLoading,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      surahNumber: surahNumber ?? this.surahNumber,
      surahName: surahName ?? this.surahName,
      ayahNumberInSurah: ayahNumberInSurah ?? this.ayahNumberInSurah,
      totalAyahs: totalAyahs ?? this.totalAyahs,
      reciterCode: reciterCode ?? this.reciterCode,
      reciterName: reciterName ?? this.reciterName,
      errorMessage: errorMessage,
    );
  }
}
