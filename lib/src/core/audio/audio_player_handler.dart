import 'package:flutter/foundation.dart';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Bridges [just_audio] with [audio_service] so playback can persist in the
/// background and be controlled via system notifications and lock-screen
/// controls.
///
/// Extends [BaseAudioHandler] and mixes in [QueueHandler] and [SeekHandler]
/// to provide a full media session implementation. Internally drives an
/// [AudioPlayer] and translates its [PlaybackEvent] stream into
/// [PlaybackState] broadcasts for platform media controls.
class AudioPlayerHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  /// The underlying [AudioPlayer] instance managed by this handler.
  final AudioPlayer _player;

  /// Creates a handler tied to [player].
  ///
  /// Listens to [AudioPlayer.playbackEventStream] and
  /// [AudioPlayer.currentIndexStream] to synchronize the audio service state.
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

  @override
  Future<void> play() async {
    debugPrint('[AudioHandler] play() from notification');
    _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  /// Seeks to the given [position] in the current media item.
  @override
  Future<void> seek(Duration position) => _player.seek(position);

  /// Jumps to the queue item at [index], seeking to the beginning.
  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    _player.seek(Duration.zero, index: index);
  }

  /// Skips to the next queue item if one is available.
  @override
  Future<void> skipToNext() async {
    if (queue.value.isEmpty) return;
    final currentIndex = _player.currentIndex ?? 0;
    if (currentIndex < queue.value.length - 1) {
      await _player.seekToNext();
    }
  }

  /// Skips to the previous queue item if one is available.
  @override
  Future<void> skipToPrevious() async {
    if (queue.value.isEmpty) return;
    await _player.seekToPrevious();
  }

  /// Maps the [AudioServiceRepeatMode] to [LoopMode] on the underlying player.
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

  /// Toggles shuffle mode based on [shuffleMode].
  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    _player.setShuffleModeEnabled(shuffleMode == AudioServiceShuffleMode.all);
  }

  /// Transforms a raw [PlaybackEvent] from just_audio into an
  /// audio_service [PlaybackState] that platform controls can consume.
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

  /// Handles custom actions from the platform. Supported action: `dispose`.
  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'dispose') {
      await _player.dispose();
    }
  }
}
