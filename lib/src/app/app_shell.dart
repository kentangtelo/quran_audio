import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/app/app_bootstrap.dart';
import 'package:quran_music/src/app/app_bottom_nav.dart';
import 'package:quran_music/src/core/di/app_dependencies.dart';
import 'package:quran_music/src/features/home/home_screen.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/search/bloc/reciters_cubit.dart';
import 'package:quran_music/src/features/search/search_screen.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_cubit.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';
import 'package:quran_music/src/features/surahs/surahs_screen.dart';

/// Root shell widget that hosts the main navigation structure.
///
/// Wraps its children in [MultiBlocProvider] for [PlayerCubit], [SurahsCubit],
/// and [RecitersCubit]. Uses [IndexedStack] to preserve the state of each
/// tab while switching via [AppBottomNav].
///
/// When [SurahsState] becomes [SurahsLoaded], the surah names are forwarded
/// to [PlayerCubit.setSurahNames] so the player can display surah names
/// during navigation.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

/// Internal state for [AppShell] that tracks the selected tab index.
class _AppShellState extends State<AppShell> {
  /// Index of the currently visible tab (0: Home, 1: Search, 2: Surahs).
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => PlayerCubit(
            AppBootstrap.audioHandler,
            AppDependencies.audioPlayer,
            AppDependencies.quranApiClient,
          ),
        ),
        BlocProvider(
          create: (_) => SurahsCubit(AppDependencies.quranApiClient)..load(),
        ),
        BlocProvider(
          create: (_) => RecitersCubit(AppDependencies.quranApiClient)..load(),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<SurahsCubit, SurahsState>(
            listener: (context, state) {
              if (state is SurahsLoaded) {
                final map = {
                  for (final surah in state.surahs)
                    surah.number: surah.englishName,
                };
                context.read<PlayerCubit>().setSurahNames(map);
              }
            },
          ),
        ],
        child: Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: const [HomeScreen(), SearchScreen(), SurahsScreen()],
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
        ),
      ),
    );
  }
}
