import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/widgets/mini_player_bar.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_cubit.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';

class SurahsScreen extends StatelessWidget {
  const SurahsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Al-Quran')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  _SearchField(),
                  const SizedBox(height: 18),
                  BlocBuilder<SurahsCubit, SurahsState>(
                    builder: (context, state) {
                      if (state is SurahsLoading || state is SurahsInitial) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (state is SurahsError) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text('Failed to load surahs.')),
                        );
                      }

                      if (state is SurahsLoaded) {
                        return Column(
                          children: state.surahs
                              .map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _SurahCard(item: item),
                                ),
                              )
                              .toList(),
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
            const MiniPlayerBar(),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search Surah, number or juz...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: const Color(0xFFF6F5F3),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: Colors.black12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: AppColors.emerald),
        ),
      ),
    );
  }
}

class _SurahCard extends StatelessWidget {
  final SurahModel item;

  const _SurahCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isActive = context.select<PlayerCubit, bool>(
      (cubit) =>
          cubit.state.isPlaying && cubit.state.surahNumber == item.number,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        final playerState = context.read<PlayerCubit>().state;
        final reciterCode = playerState.reciterCode ?? 'ar.alafasy';
        final reciterName = playerState.reciterName ?? 'Mishary Rashid Alafasy';

        context.read<PlayerCubit>().playSurah(
          surahNumber: item.number,
          surahName: item.englishName,
          reciterCode: reciterCode,
          reciterName: reciterName,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            _IndexBadge(index: item.number),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.englishName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.englishNameTranslation} • ${item.numberOfAyahs} Ayahs',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isActive)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.equalizer_rounded,
                      size: 16,
                      color: AppColors.gold,
                    ),
                  ),
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.emerald,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IndexBadge extends StatelessWidget {
  final int index;

  const _IndexBadge({required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: AppColors.emerald,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$index',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
