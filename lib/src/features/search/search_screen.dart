import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_music/src/features/shared/widgets/appbar_widget.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran_music/src/core/theme/app_colors.dart';
import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/widgets/mini_player_bar.dart';
import 'package:quran_music/src/features/search/bloc/reciters_cubit.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_cubit.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';

/// Search screen providing combined surah and reciter search.
///
/// Shows recent searches (persisted via [SharedPreferences]), a search field,
/// suggested reciters when no query is active, and scored combined results
/// matching both [SurahModel] and [ReciterEditionModel] entries.
///
/// Tapping a reciter result plays Al-Fatihah with that reciter. Tapping a
/// surah result plays that surah using the currently selected reciter.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

/// Manages the search query, recent searches list, and persistence.
class _SearchScreenState extends State<SearchScreen> {
  static const String _recentKey = 'recent_searches';

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<String> _recentSearches = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
  }

  /// Loads recent searches from [SharedPreferences].
  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_recentKey) ?? [];
    if (saved.isEmpty) {
      return;
    }

    setState(() {
      _recentSearches
        ..clear()
        ..addAll(saved);
    });
  }

  /// Persists the current [recentSearches] list to [SharedPreferences].
  Future<void> _saveRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentKey, _recentSearches);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Updates the live query string as the user types.
  void _updateQuery(String value) {
    setState(() => _query = value);
  }

  /// Submits a query, adding it to the recent list and persisting.
  ///
  /// Trims whitespace, removes duplicates (case-insensitive), inserts at the
  /// front, and caps the list at 6 entries.
  void _submitQuery(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    setState(() {
      _recentSearches.removeWhere(
        (item) => item.toLowerCase() == trimmed.toLowerCase(),
      );
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > 6) {
        _recentSearches.removeRange(6, _recentSearches.length);
      }
      _query = trimmed;
      _controller.text = trimmed;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: trimmed.length),
      );
    });
    _saveRecentSearches();
    _focusNode.unfocus();
  }

  /// Selects a recent search term and populates the field.
  void _selectRecent(String value) {
    setState(() {
      _query = value;
      _controller.text = value;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: value.length),
      );
    });
    _saveRecentSearches();
  }

  /// Clears all recent searches and persists the empty list.
  void _clearRecentSearches() {
    setState(() => _recentSearches.clear());
    _saveRecentSearches();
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
                  _SearchField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: _updateQuery,
                    onSubmitted: _submitQuery,
                  ),

                  if (_recentSearches.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: 'RECENT SEARCHES',
                      trailing: TextButton(
                        onPressed: _recentSearches.isEmpty
                            ? null
                            : _clearRecentSearches,
                        child: const Text('Clear All'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _recentSearches
                        .map(
                          (item) => _SearchChip(
                            label: item,
                            onTap: () => _selectRecent(item),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 28),
                  if (_query.trim().isNotEmpty) ...[
                    const _SectionHeader(title: 'RESULTS'),
                    const SizedBox(height: 14),
                    BlocBuilder<SurahsCubit, SurahsState>(
                      builder: (context, surahState) {
                        return BlocBuilder<RecitersCubit, RecitersState>(
                          builder: (context, reciterState) {
                            final isLoading =
                                surahState is SurahsLoading ||
                                surahState is SurahsInitial ||
                                reciterState is RecitersLoading ||
                                reciterState is RecitersInitial;

                            if (isLoading) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (surahState is SurahsError &&
                                reciterState is RecitersError) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: Text('Failed to load results.'),
                                ),
                              );
                            }

                            final lowered = _query.trim().toLowerCase();
                            final parsedNumber = int.tryParse(lowered);
                            final surahs = surahState is SurahsLoaded
                                ? surahState.surahs
                                : const <SurahModel>[];
                            final reciters = reciterState is RecitersLoaded
                                ? reciterState.reciters
                                : const <ReciterEditionModel>[];

                            final surahResults = surahs
                                .map(
                                  (surah) => _ScoredResult(
                                    score: _scoreSurah(
                                      surah,
                                      lowered,
                                      parsedNumber,
                                    ),
                                    widget: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _SurahResultCard(surah: surah),
                                    ),
                                  ),
                                )
                                .where((item) => item.score > 0)
                                .toList();

                            final reciterResults = reciters
                                .map(
                                  (reciter) => _ScoredResult(
                                    score: _scoreReciter(reciter, lowered),
                                    widget: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _ReciterCard(reciter: reciter),
                                    ),
                                  ),
                                )
                                .where((item) => item.score > 0)
                                .toList();

                            final combined = <_ScoredResult>[
                              ...surahResults,
                              ...reciterResults,
                            ]..sort((a, b) => b.score.compareTo(a.score));

                            if (combined.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: Text('No matching results.'),
                                ),
                              );
                            }

                            return Column(
                              children: combined
                                  .take(12)
                                  .map((item) => item.widget)
                                  .toList(),
                            );
                          },
                        );
                      },
                    ),
                  ] else ...[
                    const _SectionHeader(title: 'SUGGESTED RECITERS'),
                    const SizedBox(height: 14),
                    BlocBuilder<RecitersCubit, RecitersState>(
                      builder: (context, state) {
                        if (state is RecitersLoading ||
                            state is RecitersInitial) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (state is RecitersError) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text('Failed to load reciters.'),
                            ),
                          );
                        }

                        if (state is RecitersLoaded) {
                          if (state.reciters.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text('No reciters available.'),
                              ),
                            );
                          }

                          return Column(
                            children: state.reciters
                                .map(
                                  (reciter) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _ReciterCard(reciter: reciter),
                                  ),
                                )
                                .toList(),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ],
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

/// A bordered search [TextField] with a circular outline and a search icon.
class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: 'Search surahs or reciters',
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

/// A section header with a [title] and an optional [trailing] widget.
class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            letterSpacing: 0.6,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.emerald,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// A recent search chip with a history icon that re-triggers the search.
class _SearchChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SearchChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        backgroundColor: const Color(0xFFF0F0F0),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        avatar: const Icon(Icons.history, size: 18, color: Colors.black54),
        label: Text(label),
      ),
    );
  }
}

/// A card representing a reciter in the search results or suggestions list.
///
/// Shows initials, display name, and identifier. Tapping starts playback of
/// Al-Fatihah with this reciter. When this reciter is currently playing, a
/// gold indicator replaces the play icon.
class _ReciterCard extends StatelessWidget {
  final ReciterEditionModel reciter;

  const _ReciterCard({required this.reciter});

  @override
  Widget build(BuildContext context) {
    final isActive = context.select<PlayerCubit, bool>(
      (cubit) =>
          cubit.state.isPlaying &&
          cubit.state.reciterCode == reciter.identifier,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        context.read<PlayerCubit>().playSurah(
          surahNumber: 1,
          surahName: 'Al-Fatihah',
          reciterCode: reciter.identifier,
          reciterName: _displayName(reciter),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  _initials(_displayName(reciter)),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.emerald,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayName(reciter),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reciter.identifier,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? AppColors.gold : Colors.transparent,
                border: Border.all(color: AppColors.gold, width: 1.5),
              ),
              child: Icon(
                isActive ? Icons.equalizer_rounded : Icons.play_arrow_rounded,
                color: isActive ? Colors.white : AppColors.gold,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Extracts the first and last initials from [value].
  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return '';
    }
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  /// Returns the best available display name for [reciter], preferring
  /// [ReciterEditionModel.englishName] over [ReciterEditionModel.name].
  String _displayName(ReciterEditionModel reciter) {
    if (reciter.englishName.trim().isNotEmpty) {
      return reciter.englishName.trim();
    }

    return reciter.name.trim();
  }
}

/// A card representing a surah in the search results.
///
/// Shows the surah number, English name, translation, ayah count, and Arabic
/// name. Tapping starts playback with the currently selected reciter.
class _SurahResultCard extends StatelessWidget {
  final SurahModel surah;

  const _SurahResultCard({required this.surah});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        final playerState = context.read<PlayerCubit>().state;
        final reciterCode = playerState.reciterCode ?? 'ar.alafasy';
        final reciterName = playerState.reciterName ?? 'Mishary Rashid Alafasy';

        context.read<PlayerCubit>().playSurah(
          surahNumber: surah.number,
          surahName: surah.englishName,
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
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.emerald,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${surah.number}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.englishName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${surah.englishNameTranslation} • ${surah.numberOfAyahs} Ayahs',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Text(
              surah.name,
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.emerald,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Holds a relevance [score] and the corresponding [widget] for a search
/// result. Used internally for combined sorting.
class _ScoredResult {
  final int score;
  final Widget widget;

  const _ScoredResult({required this.score, required this.widget});
}

/// Computes a relevance score for a surah against [query].
///
/// Returns 0 for empty queries. Exact number match = 100, name starts-with = 80,
/// name contains = 60, translation starts-with = 50, translation contains = 30,
/// Arabic match = 20.
int _scoreSurah(SurahModel surah, String query, int? queryNumber) {
  if (query.isEmpty) {
    return 0;
  }
  if (queryNumber != null && surah.number == queryNumber) {
    return 100;
  }
  final name = surah.englishName.toLowerCase();
  final translation = surah.englishNameTranslation.toLowerCase();
  final arabic = surah.name.toLowerCase();
  if (name.startsWith(query)) {
    return 80;
  }
  if (name.contains(query)) {
    return 60;
  }
  if (translation.startsWith(query)) {
    return 50;
  }
  if (translation.contains(query)) {
    return 30;
  }
  if (arabic.contains(query)) {
    return 20;
  }
  return 0;
}

/// Computes a relevance score for a reciter against [query].
///
/// Returns 0 for empty queries. Name starts-with = 70, name contains = 50,
/// identifier starts-with = 40, identifier contains = 25.
int _scoreReciter(ReciterEditionModel reciter, String query) {
  if (query.isEmpty) {
    return 0;
  }
  final name = reciter.englishName.trim().isNotEmpty
      ? reciter.englishName.trim().toLowerCase()
      : reciter.name.trim().toLowerCase();
  final identifier = reciter.identifier.toLowerCase();
  if (name.startsWith(query)) {
    return 70;
  }
  if (name.contains(query)) {
    return 50;
  }
  if (identifier.startsWith(query)) {
    return 40;
  }
  if (identifier.contains(query)) {
    return 25;
  }
  return 0;
}
