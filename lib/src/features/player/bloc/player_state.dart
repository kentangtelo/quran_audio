/// Immutable state for [PlayerCubit] representing every aspect of the
/// audio player's current state.
///
/// Tracks loading/playing flags, playback position/duration, the currently
/// loaded surah and reciter, and any error messages. Use [copyWith] to
/// derive a new state with only the changed fields.
class PlayerState {
  /// Whether audio data is currently being fetched or buffered.
  final bool isLoading;

  /// Whether the player is actively producing audio output.
  final bool isPlaying;

  /// Current playback position within the current media item.
  final Duration position;

  /// Total duration of the current media item.
  final Duration duration;

  /// Number of the currently loaded surah, or `null` if none loaded.
  final int? surahNumber;

  /// Name of the currently loaded surah, or `null` if none loaded.
  final String? surahName;

  /// The current ayah number within the surah (1-indexed), or `null`.
  final int? ayahNumberInSurah;

  /// Total number of ayahs in the loaded surah, or `null` if unset.
  final int? totalAyahs;

  /// Reciter identifier code currently in use (e.g. `ar.alafasy`).
  final String? reciterCode;

  /// Display name of the currently selected reciter.
  final String? reciterName;

  /// Human-readable error message, or `null` if no error.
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

  /// Returns the default idle state with no surah or error.
  factory PlayerState.initial() {
    return const PlayerState(
      isLoading: false,
      isPlaying: false,
      position: Duration.zero,
      duration: Duration.zero,
    );
  }

  /// Creates a copy of this state with the given fields replaced.
  ///
  /// [errorMessage] is explicitly set to `null` when the parameter is omitted,
  /// so [clearError] can be called by omitting the field.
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
