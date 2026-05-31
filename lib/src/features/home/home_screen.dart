import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_music/src/app/app_assets.dart';

import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';
import 'package:quran_music/src/features/shared/widgets/appbar_widget.dart';

/// The home/player screen showing album artwork, surah/reciter info, an
/// animated waveform visualization, a seek slider, and playback controls.
///
/// Uses [BlocBuilder] to reactively display [PlayerState] changes for the
/// current track title, reciter name, and play/pause state.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBaWidget(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              _Artwork(),
              const SizedBox(height: 28),
              BlocBuilder<PlayerCubit, PlayerState>(
                builder: (context, state) {
                  final surahName = state.surahName ?? 'Al-Fatihah';
                  final ayahNumber = state.ayahNumberInSurah ?? 1;
                  final title = '$surahName • Ayat $ayahNumber';
                  return Text(
                    title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: AppColors.emerald,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              BlocBuilder<PlayerCubit, PlayerState>(
                builder: (context, state) {
                  final reciter = state.reciterName ?? 'Mishary Rashid Alafasy';
                  return Text(
                    reciter,
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  );
                },
              ),
              const SizedBox(height: 30),
              const _Waveform(),
              const SizedBox(height: 30),
              const _ProgressSection(),
              const SizedBox(height: 28),
              const _PlaybackControls(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders the play-button artwork image centered in a rounded container.
class _Artwork extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: const Color(0xFFE6E3E0),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Image.asset(Assets.imagesIconPlay, width: 40, height: 40),
      ),
    );
  }
}

/// Animated waveform visualization with seven bars whose heights oscillate
/// when the player is active.
class _Waveform extends StatefulWidget {
  const _Waveform();

  @override
  State<_Waveform> createState() => _WaveformState();
}

/// Manages the [AnimationController] that drives the waveform animation.
class _WaveformState extends State<_Waveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Base heights (in logical pixels) for the seven waveform bars.
  final List<double> _baseHeights = [34, 54, 80, 62, 80, 54, 34];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final isPlaying = state.isPlaying;
        if (isPlaying) {
          if (!_controller.isAnimating) {
            _controller.repeat();
          }
        } else if (_controller.isAnimating) {
          _controller.stop();
        }

        return SizedBox(
          height: 90,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final phase = _controller.value * 2 * math.pi;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(_baseHeights.length, (index) {
                  final height = _waveHeight(_baseHeights[index], phase, index);
                  return _WaveBar(height: height, color: _waveColor(index));
                }),
              );
            },
          ),
        );
      },
    );
  }

  /// Computes the animated height of a single bar using a sine wave
  /// offset by [index].
  double _waveHeight(double baseHeight, double phase, int index) {
    final offset = phase + (index * 0.8);
    final amplitude = 0.55 + 0.45 * math.sin(offset).abs();
    return baseHeight * amplitude;
  }

  /// Returns the [Color] for the bar at [index], with the center bar (index 3)
  /// highlighted in gold and outer bars fading to emerald.
  Color _waveColor(int index) {
    if (index == 3) {
      return AppColors.gold;
    }
    if (index == 0 || index == 6) {
      return AppColors.emerald.withOpacity(0.35);
    }
    if (index == 1 || index == 5) {
      return AppColors.emerald.withOpacity(0.55);
    }
    return AppColors.emerald;
  }
}

/// A single vertical bar in the waveform visualization.
class _WaveBar extends StatelessWidget {
  /// The height of the bar in logical pixels.
  final double height;

  /// The fill color of the bar.
  final Color color;

  const _WaveBar({required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Container(
        width: 10,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}

/// A current-time / total-duration label pair with a seek slider.
///
/// The slider value is bound to [PlayerState.position] and calls
/// [PlayerCubit.seek] on change.
class _ProgressSection extends StatelessWidget {
  const _ProgressSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final duration = state.duration.inSeconds > 0
            ? state.duration
            : const Duration(seconds: 1);
        final position = state.position;
        final sliderValue = position.inSeconds.clamp(0, duration.inSeconds);

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 0),
                overlayShape: SliderComponentShape.noOverlay,
                activeTrackColor: AppColors.gold,
                inactiveTrackColor: Colors.black12,
              ),
              child: Slider(
                value: sliderValue.toDouble(),
                max: duration.inSeconds.toDouble(),
                onChanged: (value) {
                  context.read<PlayerCubit>().seek(
                    Duration(seconds: value.toInt()),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatTime(position),
                  style: const TextStyle(color: Colors.black54),
                ),
                Text(
                  _formatTime(state.duration),
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Formats [duration] as `MM:SS`.
  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

/// Previous, play/pause, and next buttons centered below the progress slider.
///
/// The play button shows a loading spinner while [PlayerState.isLoading] is
/// `true`. Default surah and reciter values are used when no surah is loaded
/// yet.
class _PlaybackControls extends StatelessWidget {
  const _PlaybackControls();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final isPlaying = state.isPlaying;
        final isLoading = state.isLoading;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () {
                context.read<PlayerCubit>().playPrevious(
                  defaultSurahNumber: 1,
                  defaultReciterCode: 'ar.alafasy',
                  defaultReciterName: 'Mishary Rashid Alafasy',
                );
              },
              icon: const Icon(Icons.skip_previous_rounded),
              color: AppColors.emerald,
              iconSize: 36,
            ),
            const SizedBox(width: 28),
            GestureDetector(
              onTap: () {
                context.read<PlayerCubit>().playOrPause(
                  defaultSurahNumber: 1,
                  defaultSurahName: 'Al-Fatihah',
                  defaultReciterCode: 'ar.alafasy',
                  defaultReciterName: 'Mishary Rashid Alafasy',
                );
              },
              child: Container(
                width: 78,
                height: 78,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold,
                ),
                child: Center(
                  child: isLoading
                      ? const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 40,
                          color: Colors.white,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 28),
            IconButton(
              onPressed: () {
                context.read<PlayerCubit>().playNext(
                  defaultSurahNumber: 1,
                  defaultReciterCode: 'ar.alafasy',
                  defaultReciterName: 'Mishary Rashid Alafasy',
                );
              },
              icon: const Icon(Icons.skip_next_rounded),
              color: AppColors.emerald,
              iconSize: 36,
            ),
          ],
        );
      },
    );
  }
}
