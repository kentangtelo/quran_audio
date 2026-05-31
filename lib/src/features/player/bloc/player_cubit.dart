import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as ja;

import 'package:quran_music/src/core/audio/audio_player_handler.dart';
import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';

class PlayerCubit extends Cubit<PlayerState> {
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

  static const int _maxSurahNumber = 114;

  Map<int, String> _surahNames = const {};

  List<int> _ayahNumbers = const [];

  List<int> _ayahNumbersInSurah = const [];

  void setSurahNames(Map<int, String> names) {
    _surahNames = names;
  }

  /// Load audio satu surah penuh (per-ayat) ke queue player.
  ///
  /// Ambil daftar ayat dari API, bikin URL audio per ayat sesuai [reciterCode],
  /// isi queue [AudioPlayerHandler] buat notifikasi, dan set source audio player.
  /// Return `true` kalau sukses, `false` kalau gagal.
  ///
  /// [surahNumber] nomor surah yg mau di-load. [surahName] & [reciterName]
  /// buat tampilan UI. [reciterCode] kode qari. [bitrate] default 128 kbps.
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

  /// Hapus [PlayerState.errorMessage] dari state kalo lagi ada error.
  void clearError() {
    if (state.errorMessage == null) return;
    emit(state.copyWith(errorMessage: null));
  }

  /// Pilih qari tanpa load audio. Cuma update state biar UI ikut berubah.
  void setReciter({required String reciterCode, required String reciterName}) {
    emit(state.copyWith(reciterCode: reciterCode, reciterName: reciterName));
  }

  /// Load surah terus langsung mainin dari ayat pertama.
  ///
  /// Panggil [loadSurah], kalo sukses langsung panggil [ja.AudioPlayer.play].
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

  /// Toggle play/pause. Kalo belom ada surah yg di-load, otomatis load dulu
  /// pake [defaultSurahNumber]. Kalo lagi main ya pause, kalo pause ya main.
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

  /// Mainin ayat berikutnya. Kalo udah di ujung surah, lanjut ke surah
  /// berikutnya (putar balik ke surah 1 kalo udah sampe 114).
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

  /// Mainin ayat sebelumnya. Kalo udah di awal surah, mundur ke surah
  /// sebelumnya (putar ke surah 114 kalo dari surah 1).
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

  String _fallbackSurahName(int number) {
    return _surahNames[number] ?? 'Surah $number';
  }

  bool _isAccessDenied(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('403') || message.contains('access denied');
  }

  /// Geser posisi playback ke [position] dalam durasi audio yg lagi main.
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  /// Matiin semua stream subscription & dispose audio player biar bersih.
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
