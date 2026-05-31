import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';
import 'package:quran_music/src/features/search/bloc/reciters_cubit.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_cubit.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';
import 'package:quran_music/src/features/surahs/surahs_screen.dart';
import 'package:quran_music/src/features/surahs/surah_detail_screen.dart';

class MockPlayerCubit extends Mock implements PlayerCubit {}

class MockSurahsCubit extends Mock implements SurahsCubit {}

class MockRecitersCubit extends Mock implements RecitersCubit {}

const _testSurahs = [
  SurahModel(
    number: 1,
    englishName: 'Al-Fatihah',
    englishNameTranslation: 'The Opening',
    numberOfAyahs: 7,
    name: 'الفاتحة',
  ),
  SurahModel(
    number: 2,
    englishName: 'Al-Baqarah',
    englishNameTranslation: 'The Cow',
    numberOfAyahs: 286,
    name: 'البقرة',
  ),
];

Widget _buildSurahsScreen({
  required MockPlayerCubit playerCubit,
  required MockSurahsCubit surahsCubit,
  required MockRecitersCubit recitersCubit,
  NavigatorObserver? navigatorObserver,
}) {
  return MaterialApp(
    navigatorObservers: [
      if (navigatorObserver != null) navigatorObserver,
    ],
    home: MultiBlocProvider(
      providers: [
        BlocProvider<PlayerCubit>.value(value: playerCubit),
        BlocProvider<SurahsCubit>.value(value: surahsCubit),
        BlocProvider<RecitersCubit>.value(value: recitersCubit),
      ],
      child: const SurahsScreen(),
    ),
  );
}

void main() {
  late MockPlayerCubit playerCubit;
  late MockSurahsCubit surahsCubit;
  late MockRecitersCubit recitersCubit;
  late StreamController<PlayerState> playerStream;
  late StreamController<SurahsState> surahsStream;
  late StreamController<RecitersState> recitersStream;

  setUp(() {
    playerCubit = MockPlayerCubit();
    surahsCubit = MockSurahsCubit();
    recitersCubit = MockRecitersCubit();

    playerStream = StreamController<PlayerState>.broadcast();
    surahsStream = StreamController<SurahsState>.broadcast();
    recitersStream = StreamController<RecitersState>.broadcast();

    when(() => playerCubit.stream)
        .thenAnswer((_) => playerStream.stream);
    when(() => playerCubit.state).thenReturn(PlayerState.initial());

    when(() => surahsCubit.stream).thenAnswer((_) => surahsStream.stream);
    when(() => surahsCubit.state).thenReturn(const SurahsInitial());

    when(() => recitersCubit.stream).thenAnswer((_) => recitersStream.stream);
    when(() => recitersCubit.state).thenReturn(const RecitersInitial());
  });

  tearDown(() {
    playerStream.close();
    surahsStream.close();
    recitersStream.close();
  });

  testWidgets('renders the search field for surahs', (tester) async {
    await tester.pumpWidget(_buildSurahsScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search Surah, number or juz...'), findsOneWidget);
  });

  testWidgets('shows loading indicator initially', (tester) async {
    when(() => surahsCubit.state).thenReturn(const SurahsLoading());

    await tester.pumpWidget(_buildSurahsScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows list of surahs when loaded', (tester) async {
    when(() => surahsCubit.state)
        .thenReturn(const SurahsLoaded(_testSurahs));

    await tester.pumpWidget(_buildSurahsScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('Al-Baqarah'), findsOneWidget);
    expect(find.text('The Opening \u2022 7 Ayahs'), findsOneWidget);
    expect(find.text('The Cow \u2022 286 Ayahs'), findsOneWidget);
  });

  testWidgets('shows error message when loading fails', (tester) async {
    when(() => surahsCubit.state)
        .thenReturn(const SurahsError('Failed to load surahs.'));

    await tester.pumpWidget(_buildSurahsScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    expect(find.text('Failed to load surahs.'), findsOneWidget);
  });

  testWidgets('filters surahs by search query', (tester) async {
    when(() => surahsCubit.state)
        .thenReturn(const SurahsLoaded(_testSurahs));

    await tester.pumpWidget(_buildSurahsScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'Baqarah');
    await tester.pump();

    expect(find.text('Al-Fatihah'), findsNothing);
    expect(find.text('Al-Baqarah'), findsOneWidget);
  });

  testWidgets('tapping a surah navigates to detail screen', (tester) async {
    final navigatorObserver = _MockNavigatorObserver();

    when(() => surahsCubit.state)
        .thenReturn(const SurahsLoaded(_testSurahs));

    await tester.pumpWidget(_buildSurahsScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
      navigatorObserver: navigatorObserver,
    ));
    await tester.pump();

    await tester.tap(find.text('Al-Fatihah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(navigatorObserver.pushedRoutes, isNotEmpty);
    expect(find.byType(SurahDetailScreen), findsOneWidget);
  });
}

class _MockNavigatorObserver extends Mock implements NavigatorObserver {
  final List<Route<dynamic>> pushedRoutes = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route);
  }
}
