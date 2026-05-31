import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/features/surahs/bloc/surahs_state.dart';

///
class SurahsCubit extends Cubit<SurahsState> {
  SurahsCubit(this._client) : super(const SurahsInitial());

  final QuranApiClient _client;

  ///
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
