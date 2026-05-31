import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/widgets/mini_player_bar.dart';
import 'package:quran_music/src/features/search/bloc/reciters_cubit.dart';
import 'package:quran_music/src/features/shared/widgets/appbar_widget.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_cubit.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';
import 'package:quran_music/src/features/surahs/surah_detail_screen.dart';

/// Screen listing all 114 surahs with a search field for filtering by name,
/// number, or translation.
///
/// Listens to [SurahsState] via [BlocBuilder] and renders each surah as a
/// [_SurahCard]. Tapping a card navigates to [SurahDetailScreen]. A
/// [MiniPlayerBar] is shown at the bottom.
class SurahsScreen extends StatefulWidget {
  const SurahsScreen({super.key});

  @override
  State<SurahsScreen> createState() => _SurahsScreenState();
}

/// Manages the local search query and filters the surah list in real time.
class _SurahsScreenState extends State<SurahsScreen> {
  final TextEditingController _searchController = TextEditingController();

  /// The current search query used to filter the surah list.
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBaWidget(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  _SearchField(controller: _searchController),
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
                        final filteredSurahs = state.surahs.where((surah) {
                          final queryLower = _query.toLowerCase();
                          final surahNameLower = surah.englishName
                              .toLowerCase();
                          final translationLower = surah.englishNameTranslation
                              .toLowerCase();
                          final surahNumber = surah.number.toString();

                          return surahNameLower.contains(queryLower) ||
                              translationLower.contains(queryLower) ||
                              surahNumber.contains(queryLower);
                        }).toList();

                        return Column(
                          children: filteredSurahs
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

/// A local search [TextField] for filtering surahs by name, number, or
/// translation.
class _SearchField extends StatelessWidget {
  final TextEditingController controller;

  const _SearchField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Search Surah, number or juz...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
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

/// A card representing a single surah in the list.
///
/// Displays the surah number, English name, translation/ayah count, and
/// Arabic name. Indicates via a gold equalizer icon when this surah is
/// currently playing. Tapping navigates to [SurahDetailScreen].
class _SurahCard extends StatelessWidget {
  /// The surah data to display.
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
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SurahDetailScreen(
              surah: item,
              playerCubit: context.read<PlayerCubit>(),
              recitersCubit: context.read<RecitersCubit>(),
            ),
          ),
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

/// A circular badge showing the surah number.
class _IndexBadge extends StatelessWidget {
  /// The surah number (1–114).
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
