import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as ja;

import 'package:quran_music/src/core/audio/audio_player_handler.dart';
import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';

/// [Cubit] that manages all audio playback state and exposes high-level
/// playback actions (load, play, pause, next, previous, seek).
///
/// Listens to streams from [just_audio.AudioPlayer] to automatically emit
/// [PlayerState] updates for position, duration, loading, and current ayah
/// index. Synchronizes the [AudioPlayerHandler] queue so that system
/// notifications and lock-screen controls stay in sync.
class PlayerCubit extends Cubit<PlayerState> {
  /// Creates the cubit, wiring up playback event, position, duration, and
  /// index streams from [player].
  PlayerCubit(this._handler, this._player, this._client)
      : super(PlayerState.initial()) {
    _playerStateSub = _player.playerStateStream.listen((playerState) {
      final isLoading =
          playerState.processingState == ja.ProcessingState.loading ||
              playerState.processingState == ja.ProcessingState.buffering;
      emit(
        state.copyWith(isLoading: isLoading, isPlaying: playerState.playing),
      );
    });

    _positionSub = _player.positionStream.listen((position) {
      emit(state.copyWith(position: position));
    });

    _durationSub = _player.durationStream.listen((duration) {
      if (duration != null) {
        emit(state.copyWith(duration: duration));
      }
    });

    _indexSub = _player.currentIndexStream.listen((index) {
      if (index == null || index < 0 || index >= _ayahNumbersInSurah.length) {
        return;
      }
      emit(state.copyWith(ayahNumberInSurah: _ayahNumbersInSurah[index]));
    });
  }

  final AudioPlayerHandler _handler;
  final ja.AudioPlayer _player;
  final QuranApiClient _client;
  StreamSubscription<ja.PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<int?>? _indexSub;

  /// Maximum surah number (An-Nas).
  static const int _maxSurahNumber = 114;

  /// Cached surah names used for fallback display when navigating between
  /// surahs. Set via [setSurahNames].
  Map<int, String> _surahNames = const {};

  /// Global ayah numbers (1–6236) for the currently loaded surah.
  List<int> _ayahNumbers = const [];

  /// Ayah numbers within the surah (1-indexed) for the currently loaded surah.
  List<int> _ayahNumbersInSurah = const [];

  /// Stores the surah name lookup so the player can display names when
  /// navigating between surahs.
  void setSurahNames(Map<int, String> names) {
    _surahNames = names;
  }

  /// Loads a surah's audio into the player queue and emits a loading state.
  ///
  /// Fetches the ayah list from the API, builds per-ayah [AudioSource] URIs,
  /// populates the [AudioPlayerHandler] queue, and sets the concatenating audio
  /// source. Returns `true` on success, `false` on failure.
  ///
  /// [surahNumber] is the surah to load. [surahName] and [reciterName] are
  /// used for display. [reciterCode] selects the audio edition. [bitrate]
  /// defaults to 128 kbps.
  Future<bool> loadSurah({
    required int surahNumber,
    required String surahName,
    required String reciterCode,
    required String reciterName,
    int bitrate = 128,
  }) async {
    await _player.stop();
    emit(
      state.copyWith(
        isLoading: true,
        surahNumber: surahNumber,
        surahName: surahName,
        ayahNumberInSurah: 1,
        reciterCode: reciterCode,
        reciterName: reciterName,
        errorMessage: null,
      ),
    );

    try {
      final ayahs = await _client.fetchSurahAyahs(surahNumber);
      _ayahNumbers = ayahs.map((ayah) => ayah.number).toList();
      _ayahNumbersInSurah = ayahs.map((ayah) => ayah.numberInSurah).toList();

      final sources = <ja.AudioSource>[];
      final mediaItems = <MediaItem>[];
      for (int i = 0; i < _ayahNumbers.length; i++) {
        final ayahNumber = _ayahNumbers[i];
        final ayahInSurah = _ayahNumbersInSurah[i];
        final url = QuranApiClient.buildAyahAudioUrl(
          ayahNumber: ayahNumber,
          reciterCode: reciterCode,
          bitrate: bitrate,
        );
        final mediaItem = MediaItem(
          id: '$ayahNumber',
          title: surahName,
          artist: reciterName,
          album: 'Al-Quran',
          displayTitle: surahName,
          displaySubtitle: '$reciterName \u2022 Ayah $ayahInSurah',
          extras: {'url': url},
        );
        mediaItems.add(mediaItem);
        sources.add(ja.AudioSource.uri(Uri.parse(url), tag: mediaItem));
      }

      _handler.queue.add(mediaItems);
      if (mediaItems.isNotEmpty) {
        _handler.mediaItem.add(mediaItems[0]);
      }

      await _player.setAudioSource(
        ja.ConcatenatingAudioSource(children: sources),
      );
      emit(state.copyWith(totalAyahs: _ayahNumbers.length));
      return true;
    } catch (error) {
      await _player.stop();
      final message = _isAccessDenied(error)
          ? 'Access denied'
          : 'Failed to load audio.';
      emit(
        state.copyWith(
          isLoading: false,
          isPlaying: false,
          errorMessage: message,
        ),
      );
      return false;
    }
  }

  /// Clears the [PlayerState.errorMessage] if one is currently set.
  void clearError() {
    if (state.errorMessage == null) return;
    emit(state.copyWith(errorMessage: null));
  }

  /// Updates the active reciter without loading audio.
  ///
  /// [reciterCode] and [reciterName] are emitted into the state so UI can
  /// reflect the selection.
  void setReciter({required String reciterCode, required String reciterName}) {
    emit(state.copyWith(reciterCode: reciterCode, reciterName: reciterName));
  }

  /// Loads and immediately starts playback of a surah from the first ayah.
  ///
  /// Calls [loadSurah] and, on success, calls [ja.AudioPlayer.play].
  Future<void> playSurah({
    required int surahNumber,
    required String surahName,
    required String reciterCode,
    required String reciterName,
  }) async {
    final loaded = await loadSurah(
      surahNumber: surahNumber,
      surahName: surahName,
      reciterCode: reciterCode,
      reciterName: reciterName,
    );
    if (!loaded) return;
    await _player.play();
  }

  /// Loads (if needed) and starts playback from a specific [ayahNumberInSurah].
  ///
  /// If the same surah is already loaded, seeks directly to the ayah index;
  /// otherwise calls [loadSurah] first.
  Future<void> playSurahFromAyah({
    required int surahNumber,
    required String surahName,
    required String reciterCode,
    required String reciterName,
    required int ayahNumberInSurah,
  }) async {
    if (state.surahNumber != surahNumber || _ayahNumbers.isEmpty) {
      final loaded = await loadSurah(
        surahNumber: surahNumber,
        surahName: surahName,
        reciterCode: reciterCode,
        reciterName: reciterName,
      );
      if (!loaded) return;
    }

    final safeIndex = ayahNumberInSurah <= 1 ? 0 : ayahNumberInSurah - 1;
    final index = safeIndex.clamp(0, _ayahNumbers.length - 1);
    await _player.seek(Duration.zero, index: index);
    await _player.play();
  }

  /// Toggles between play and pause.
  ///
  /// If no surah is loaded yet, uses [defaultSurahNumber] and related defaults
  /// to load and start playback. If already playing, pauses.
  Future<void> playOrPause({
    required int defaultSurahNumber,
    required String defaultSurahName,
    required String defaultReciterCode,
    required String defaultReciterName,
  }) async {
    if (_player.playing) {
      await _player.pause();
      return;
    }

    if (state.surahNumber == null) {
      final reciterCode = state.reciterCode ?? defaultReciterCode;
      final reciterName = state.reciterName ?? defaultReciterName;
      final loaded = await loadSurah(
        surahNumber: defaultSurahNumber,
        surahName: defaultSurahName,
        reciterCode: reciterCode,
        reciterName: reciterName,
      );
      if (!loaded) return;
    }

    await _player.play();
  }

  /// Plays the next ayah in the current surah, or advances to the next
  /// surah if at the end of the current one.
  ///
  /// When the queue has a next item, seeks to it. Otherwise, loads the next
  /// surah (wrapping from 114 to 1) using the current reciter.
  Future<void> playNext({
    required int defaultSurahNumber,
    required String defaultReciterCode,
    required String defaultReciterName,
  }) async {
    if (_player.hasNext) {
      await _player.seekToNext();
      await _player.play();
      return;
    }

    final current = state.surahNumber ?? defaultSurahNumber;
    final nextSurah = current >= _maxSurahNumber ? 1 : current + 1;
    final reciterCode = state.reciterCode ?? defaultReciterCode;
    final reciterName = state.reciterName ?? defaultReciterName;

    await playSurah(
      surahNumber: nextSurah,
      surahName: _fallbackSurahName(nextSurah),
      reciterCode: reciterCode,
      reciterName: reciterName,
    );
  }

  /// Plays the previous ayah in the current surah, or jumps to the previous
  /// surah if already at the beginning.
  ///
  /// When the queue has a previous item, seeks to it. Otherwise, loads the
  /// previous surah (wrapping from 1 to 114) using the current reciter.
  Future<void> playPrevious({
    required int defaultSurahNumber,
    required String defaultReciterCode,
    required String defaultReciterName,
  }) async {
    if (_player.hasPrevious) {
      await _player.seekToPrevious();
      await _player.play();
      return;
    }

    final current = state.surahNumber ?? defaultSurahNumber;
    final previousSurah = current <= 1 ? _maxSurahNumber : current - 1;
    final reciterCode = state.reciterCode ?? defaultReciterCode;
    final reciterName = state.reciterName ?? defaultReciterName;

    await playSurah(
      surahNumber: previousSurah,
      surahName: _fallbackSurahName(previousSurah),
      reciterCode: reciterCode,
      reciterName: reciterName,
    );
  }

  /// Returns a cached surah name for [number], or a fallback string.
  String _fallbackSurahName(int number) {
    return _surahNames[number] ?? 'Surah $number';
  }

  /// Checks whether [error] indicates an HTTP 403 or access-denied response.
  bool _isAccessDenied(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('403') || message.contains('access denied');
  }

  /// Seeks to an absolute [position] within the current media item.
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  /// Cancels all stream subscriptions and disposes the audio player.
  @override
  Future<void> close() async {
    await _playerStateSub?.cancel();
    await _positionSub?.cancel();
    await _durationSub?.cancel();
    await _indexSub?.cancel();
    await _player.dispose();
    return super.close();
  }
}
