import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';

/// A compact, persistent player bar widget that shows the current playback
/// info, play/pause/skip controls, and a linear progress indicator.
///
/// Listens for [PlayerState] errors via [BlocListener] and shows a [SnackBar]
/// when the [PlayerState.errorMessage] changes to a non-null value.
class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        child: BlocListener<PlayerCubit, PlayerState>(
          listenWhen: (previous, current) =>
              previous.errorMessage != current.errorMessage &&
              current.errorMessage != null,
          listener: (context, state) {
            final message = state.errorMessage ?? 'Access denied';
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
            context.read<PlayerCubit>().clearError();
          },
          child: BlocBuilder<PlayerCubit, PlayerState>(
            builder: (context, state) {
              final durationSeconds = state.duration.inSeconds;
              final progress = durationSeconds > 0
                  ? state.position.inSeconds / durationSeconds
                  : 0.0;
              final surahName = state.surahName ?? 'Al-Fatihah';
              final ayahNumber = state.ayahNumberInSurah ?? 1;
              final title = '$surahName • Ayat $ayahNumber';
              final reciter = state.reciterName ?? 'Mishary Rashid Alafasy';

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.black12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 10,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.emerald,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.music_note,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                reciter,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            context.read<PlayerCubit>().playPrevious(
                              defaultSurahNumber: 1,
                              defaultReciterCode: 'ar.alafasy',
                              defaultReciterName: 'Mishary Rashid Alafasy',
                            );
                          },
                          icon: const Icon(Icons.skip_previous_rounded),
                          color: Colors.black45,
                        ),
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
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.emerald,
                            ),
                            child: Center(
                              child: state.isLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.0,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Icon(
                                      state.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                    ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            context.read<PlayerCubit>().playNext(
                              defaultSurahNumber: 1,
                              defaultReciterCode: 'ar.alafasy',
                              defaultReciterName: 'Mishary Rashid Alafasy',
                            );
                          },
                          icon: const Icon(Icons.skip_next_rounded),
                          color: Colors.black45,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 3,
                        backgroundColor: Colors.black12,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.gold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
