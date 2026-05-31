import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:quran_music/src/features/home/home_screen.dart';
import 'package:quran_music/src/features/player/bloc/player_cubit.dart';
import 'package:quran_music/src/features/player/bloc/player_state.dart';

class MockPlayerCubit extends Mock implements PlayerCubit {}

Widget _buildHomeScreen(MockPlayerCubit playerCubit) {
  return MaterialApp(
    home: BlocProvider<PlayerCubit>.value(
      value: playerCubit,
      child: const HomeScreen(),
    ),
  );
}

void main() {
  late MockPlayerCubit playerCubit;
  late StreamController<PlayerState> playerStream;

  setUp(() {
    playerCubit = MockPlayerCubit();
    playerStream = StreamController<PlayerState>.broadcast();

    when(() => playerCubit.stream)
        .thenAnswer((_) => playerStream.stream);
    when(() => playerCubit.state).thenReturn(PlayerState.initial());
  });

  tearDown(() {
    playerStream.close();
  });

  testWidgets('renders the home screen with artwork image', (tester) async {
    await tester.pumpWidget(_buildHomeScreen(playerCubit));
    await tester.pump();

    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('shows default title Al-Fatihah Ayat 1', (tester) async {
    await tester.pumpWidget(_buildHomeScreen(playerCubit));
    await tester.pump();

    expect(find.text('Al-Fatihah \u2022 Ayat 1'), findsOneWidget);
  });

  testWidgets('shows default reciter name', (tester) async {
    await tester.pumpWidget(_buildHomeScreen(playerCubit));
    await tester.pump();

    expect(find.text('Mishary Rashid Alafasy'), findsOneWidget);
  });

  testWidgets('contains playback controls', (tester) async {
    await tester.pumpWidget(_buildHomeScreen(playerCubit));
    await tester.pump();

    expect(find.byIcon(Icons.skip_previous_rounded), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);
  });

  testWidgets('shows waveform visualization', (tester) async {
    await tester.pumpWidget(_buildHomeScreen(playerCubit));
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.height == 90,
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows progress slider', (tester) async {
    await tester.pumpWidget(_buildHomeScreen(playerCubit));
    await tester.pump();

    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('displays current surah and reciter from player state',
      (tester) async {
    when(() => playerCubit.state).thenReturn(
      PlayerState.initial().copyWith(
        surahName: 'Al-Baqarah',
        ayahNumberInSurah: 5,
        reciterName: 'Abdurrahmaan As-Sudais',
      ),
    );

    await tester.pumpWidget(_buildHomeScreen(playerCubit));
    await tester.pump();

    expect(find.text('Al-Baqarah \u2022 Ayat 5'), findsOneWidget);
    expect(find.text('Abdurrahmaan As-Sudais'), findsOneWidget);
  });
}
