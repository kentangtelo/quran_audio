import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';

/// [Cubit] that manages the list of all 114 surahs.
///
/// Calls [QuranApiClient.fetchSurahs] and transitions through
/// [SurahsInitial] → [SurahsLoading] → [SurahsLoaded] or [SurahsError].
class SurahsCubit extends Cubit<SurahsState> {
  /// Creates the cubit in [SurahsInitial] state.
  SurahsCubit(this._client) : super(const SurahsInitial());

  final QuranApiClient _client;

  /// Fetches the surah list from the API.
  ///
  /// Emits [SurahsLoading] before the request and either [SurahsLoaded]
  /// on success or [SurahsError] on failure.
  Future<void> load() async {
    emit(const SurahsLoading());
    try {
      final surahs = await _client.fetchSurahs();
      emit(SurahsLoaded(surahs));
    } catch (_) {
      emit(const SurahsError('Failed to load surahs.'));
    }
  }
}
