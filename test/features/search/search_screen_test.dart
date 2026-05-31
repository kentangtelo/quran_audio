import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran_music/src/data/models/reciter_edition_model.dart';
import 'package:quran_music/src/data/models/surah_model.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';
import 'package:quran_music/src/features/search/bloc/reciters_cubit.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';
import 'package:quran_music/src/features/search/search_screen.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_cubit.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';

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

const _testReciters = [
  ReciterEditionModel(
    identifier: 'ar.alafasy',
    englishName: 'Mishary Rashid Alafasy',
    name: 'مشاري راشد العفاسي',
    language: 'ar',
    format: 'audio',
    type: 'versebyverse',
  ),
  ReciterEditionModel(
    identifier: 'ar.abdurrahmaansudais',
    englishName: 'Abdurrahmaan As-Sudais',
    name: 'عبدالرحمن السديس',
    language: 'ar',
    format: 'audio',
    type: 'versebyverse',
  ),
];

Widget _buildSearchScreen({
  required MockPlayerCubit playerCubit,
  required MockSurahsCubit surahsCubit,
  required MockRecitersCubit recitersCubit,
}) {
  return MaterialApp(
    home: MultiBlocProvider(
      providers: [
        BlocProvider<PlayerCubit>.value(value: playerCubit),
        BlocProvider<SurahsCubit>.value(value: surahsCubit),
        BlocProvider<RecitersCubit>.value(value: recitersCubit),
      ],
      child: const SearchScreen(),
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
    SharedPreferences.setMockInitialValues({});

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

  testWidgets('renders the search input field', (tester) async {
    await tester.pumpWidget(_buildSearchScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search surahs or reciters'), findsOneWidget);
  });

  testWidgets('shows suggested reciters when query is empty and data loaded',
      (tester) async {
    when(() => recitersCubit.state)
        .thenReturn(const RecitersLoaded(_testReciters));

    await tester.pumpWidget(_buildSearchScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    expect(find.text('SUGGESTED RECITERS'), findsOneWidget);
    expect(find.text('Mishary Rashid Alafasy'), findsAtLeastNWidgets(1));
    expect(find.text('ar.alafasy'), findsOneWidget);
  });

  testWidgets('shows recent searches when available', (tester) async {
    SharedPreferences.setMockInitialValues({
      'recent_searches': ['Al-Baqarah', 'Mishary'],
    });

    await tester.pumpWidget(_buildSearchScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();
    await tester.pump();

    expect(find.text('RECENT SEARCHES'), findsOneWidget);
    expect(find.text('Al-Baqarah'), findsOneWidget);
    expect(find.text('Mishary'), findsOneWidget);
  });

  testWidgets('typing in search field triggers result display', (tester) async {
    when(() => surahsCubit.state)
        .thenReturn(const SurahsLoaded(_testSurahs));
    when(() => recitersCubit.state)
        .thenReturn(const RecitersLoaded(_testReciters));

    await tester.pumpWidget(_buildSearchScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'fatihah');
    await tester.pump();

    expect(find.text('RESULTS'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
  });

  testWidgets('shows "No matching results" for unknown query', (tester) async {
    when(() => surahsCubit.state)
        .thenReturn(const SurahsLoaded(_testSurahs));
    when(() => recitersCubit.state)
        .thenReturn(const RecitersLoaded(_testReciters));

    await tester.pumpWidget(_buildSearchScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'xyzunknown');
    await tester.pump();

    expect(find.text('No matching results.'), findsOneWidget);
  });

  testWidgets('shows loading indicator when data is loading', (tester) async {
    when(() => surahsCubit.state).thenReturn(const SurahsLoading());
    when(() => recitersCubit.state).thenReturn(const RecitersLoading());

    await tester.pumpWidget(_buildSearchScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'test');
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('clearing recent searches works', (tester) async {
    SharedPreferences.setMockInitialValues({
      'recent_searches': ['Al-Fatihah', 'Al-Baqarah'],
    });

    await tester.pumpWidget(_buildSearchScreen(
      playerCubit: playerCubit,
      surahsCubit: surahsCubit,
      recitersCubit: recitersCubit,
    ));
    await tester.pump();
    await tester.pump();

    expect(find.text('Clear All'), findsOneWidget);

    await tester.tap(find.text('Clear All'));
    await tester.pump();

    expect(find.text('RECENT SEARCHES'), findsNothing);
  });
}
