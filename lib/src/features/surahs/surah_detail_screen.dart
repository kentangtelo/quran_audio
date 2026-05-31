import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/core/di/app_dependencies.dart';
import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/data/models/ayah_model.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';
import 'package:quran_music/src/features/player/widgets/mini_player_bar.dart';
import 'package:quran_music/src/features/search/bloc/reciters_cubit.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';

class SurahDetailScreen extends StatelessWidget {
  final SurahModel surah;

  final PlayerCubit playerCubit;

  final RecitersCubit recitersCubit;

  const SurahDetailScreen({
    super.key,
    required this.surah,
    required this.playerCubit,
    required this.recitersCubit,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: playerCubit),
        BlocProvider.value(value: recitersCubit),
      ],
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          title: Text(
            surah.englishName,
            style: const TextStyle(
              color: AppColors.emerald,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: false,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: FutureBuilder<List<AyahModel>>(
                  future: AppDependencies.quranApiClient.fetchSurahAyahs(
                    surah.number,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return const Center(child: Text('Failed to load ayahs.'));
                    }

                    final ayahs = snapshot.data ?? const <AyahModel>[];
                    if (ayahs.isEmpty) {
                      return const Center(child: Text('No ayahs available.'));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      itemCount: ayahs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final ayah = ayahs[index];
                        return _AyahCard(ayah: ayah, surah: surah);
                      },
                    );
                  },
                ),
              ),
              const MiniPlayerBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  final AyahModel ayah;

  final SurahModel surah;

  const _AyahCard({required this.ayah, required this.surah});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final isActive =
            state.surahNumber == surah.number &&
            state.ayahNumberInSurah == ayah.numberInSurah;
        final reciterCode = state.reciterCode ?? 'ar.alafasy';
        final reciterName = state.reciterName ?? 'Mishary Rashid Alafasy';

        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            final reciter = await _pickReciter(
              context,
              defaultCode: reciterCode,
              defaultName: reciterName,
            );
            if (reciter == null) {
              return;
            }

            if (!context.mounted) return;

            context.read<PlayerCubit>().setReciter(
              reciterCode: reciter.identifier,
              reciterName: _displayName(reciter),
            );

            context.read<PlayerCubit>().playSurahFromAyah(
              surahNumber: surah.number,
              surahName: surah.englishName,
              reciterCode: reciter.identifier,
              reciterName: _displayName(reciter),
              ayahNumberInSurah: ayah.numberInSurah,
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE6E2DA)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    _IndexBadge(index: ayah.numberInSurah),
                    const SizedBox(height: 10),
                    _PlayBadge(isActive: isActive),
                  ],
                ),
                const SizedBox(width: 12),
                Container(
                  width: 2,
                  height: 56,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6E2DA),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (ayah.text.isNotEmpty)
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            ayah.text,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 20,
                              height: 1.7,
                              color: AppColors.emerald,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Buka bottom sheet buat pilih qari, return [ReciterEditionModel] atau null kalo user cancel.
  Future<ReciterEditionModel?> _pickReciter(
    BuildContext context, {
    required String defaultCode,
    required String defaultName,
  }) async {
    return showModalBottomSheet<ReciterEditionModel>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: context.read<RecitersCubit>(),
          child: SafeArea(
            child: SizedBox(
              height: MediaQuery.of(sheetContext).size.height * 0.6,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Expanded(
                      child: BlocBuilder<RecitersCubit, RecitersState>(
                        builder: (context, state) {
                          if (state is RecitersLoading ||
                              state is RecitersInitial) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (state is RecitersError) {
                            return const Center(
                              child: Text('Failed to load reciters.'),
                            );
                          }

                          if (state is RecitersLoaded) {
                            final reciters = state.reciters;
                            if (reciters.isEmpty) {
                              return const Center(
                                child: Text('No reciters available.'),
                              );
                            }

                            return ListView.separated(
                              itemCount: reciters.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final reciter = reciters[index];
                                final isSelected =
                                    reciter.identifier == defaultCode;
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    _displayName(reciter),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? AppColors.emerald
                                          : AppColors.ink,
                                    ),
                                  ),
                                  subtitle: Text(
                                    reciter.identifier,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: AppColors.emerald,
                                        )
                                      : const Icon(Icons.chevron_right),
                                  onTap: () {
                                    Navigator.of(sheetContext).pop(reciter);
                                  },
                                );
                              },
                            );
                          }

                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Default: $defaultName',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Ambil englishName kalo ada, kalo kosong pake name arabic.
  String _displayName(ReciterEditionModel reciter) {
    if (reciter.englishName.trim().isNotEmpty) {
      return reciter.englishName.trim();
    }

    return reciter.name.trim();
  }
}

class _IndexBadge extends StatelessWidget {
  final int index;

  const _IndexBadge({required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: Color(0xFFE9EEE7),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$index',
          style: const TextStyle(
            color: AppColors.emerald,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _PlayBadge extends StatelessWidget {
  final bool isActive;

  const _PlayBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? AppColors.emerald : Colors.white,
        border: Border.all(color: AppColors.emerald, width: 1.2),
      ),
      child: Icon(
        isActive ? Icons.equalizer_rounded : Icons.play_arrow_rounded,
        color: isActive ? Colors.white : AppColors.emerald,
        size: 16,
      ),
    );
  }
}
