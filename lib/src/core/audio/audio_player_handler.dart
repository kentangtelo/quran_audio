import 'package:flutter/foundation.dart';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  final AudioPlayer _player;

  AudioPlayerHandler(this._player) {
    debugPrint('[AudioHandler] created');
    _player.playbackEventStream.listen((event) {
      final state = _transformEvent(event);
      debugPrint(
        '[AudioHandler] event: ${event.processingState} '
        'playing=${_player.playing} '
        'queueIdx=${event.currentIndex} '
        '-> broadcasting playing=${state.playing} '
        'procState=${state.processingState}',
      );
      playbackState.add(state);
    });
    _player.currentIndexStream.listen((index) {
      debugPrint('[AudioHandler] currentIndex: $index queueLen=${queue.value.length}');
      if (index != null && index < queue.value.length) {
        mediaItem.add(queue.value[index]);
      }
    });
    debugPrint('[AudioHandler] ready');
  }

  /// Mulai atau lanjutin playback. Dipanggil dari notifikasi atau lock screen.
  @override
  Future<void> play() async {
    debugPrint('[AudioHandler] play() from notification');
    _player.play();
  }

  /// Jeda playback sementara, posisi tetep keinget.
  @override
  Future<void> pause() => _player.pause();

  /// Stop total playback dan reset posisi ke awal.
  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    _player.seek(Duration.zero, index: index);
  }

  @override
  Future<void> skipToNext() async {
    if (queue.value.isEmpty) return;
    final currentIndex = _player.currentIndex ?? 0;
    if (currentIndex < queue.value.length - 1) {
      await _player.seekToNext();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (queue.value.isEmpty) return;
    await _player.seekToPrevious();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    switch (repeatMode) {
      case AudioServiceRepeatMode.none:
        _player.setLoopMode(LoopMode.off);
      case AudioServiceRepeatMode.one:
        _player.setLoopMode(LoopMode.one);
      case AudioServiceRepeatMode.group:
      case AudioServiceRepeatMode.all:
        _player.setLoopMode(LoopMode.all);
    }
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    _player.setShuffleModeEnabled(shuffleMode == AudioServiceShuffleMode.all);
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    final hasPrev = _player.hasPrevious;
    final hasNext = _player.hasNext;
    final controls = <MediaControl>[
      if (hasPrev) MediaControl.skipToPrevious,
      if (_player.playing) MediaControl.pause else MediaControl.play,
      if (hasNext) MediaControl.skipToNext,
    ];
    final systemActions = {
      MediaAction.seek,
      MediaAction.seekForward,
      MediaAction.seekBackward,
    };
    final processingState = {
      ProcessingState.idle: AudioProcessingState.idle,
      ProcessingState.loading: AudioProcessingState.loading,
      ProcessingState.buffering: AudioProcessingState.buffering,
      ProcessingState.ready: AudioProcessingState.ready,
      ProcessingState.completed: AudioProcessingState.completed,
    }[event.processingState]!;
    final playing = _player.playing &&
        event.processingState != ProcessingState.idle &&
        event.processingState != ProcessingState.completed;
    return PlaybackState(
      controls: controls,
      systemActions: systemActions,
      androidCompactActionIndices: [0, 1, 2],
      processingState: processingState,
      playing: playing,
      updatePosition: event.updatePosition,
      bufferedPosition: event.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'dispose') {
      await _player.dispose();
    }
  }
}
