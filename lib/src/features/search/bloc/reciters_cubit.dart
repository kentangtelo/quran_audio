import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';

/// [Cubit] that manages the list of available reciter editions.
///
/// Calls [QuranApiClient.fetchReciters] with a predefined allowlist of Arabic
/// verse-by-verse audio editions and emits the corresponding [RecitersState]
/// transitions: [RecitersInitial] → [RecitersLoading] → [RecitersLoaded] or
/// [RecitersError].
class RecitersCubit extends Cubit<RecitersState> {
  /// Creates the cubit in [RecitersInitial] state.
  RecitersCubit(this._client) : super(const RecitersInitial());

  final QuranApiClient _client;

  /// Whitelist of reciter identifier codes to fetch.
  static const List<String> _allowedReciters = [
    'ar.abdulbasitmurattal',
    'ar.abdullahbasfar',
    'ar.abdulsamad',
    'ar.abdurrahmaansudais',
    'ar.ahmedajamy',
    'ar.alafasy',
    'ar.aymanswoaid',
    'ar.hanirifai',
    'ar.hudhaify',
    'ar.husary',
    'ar.husarymujawwad',
    'ar.ibrahimakhbar',
    'ar.mahermuaiqly',
    'ar.minshawi',
    'ar.minshawimujawwad',
    'ar.muhammadayyoub',
    'ar.muhammadjibreel',
    'ar.parhizgar',
    'ar.saoodshuraym',
    'ar.shaatree',
  ];

  /// Fetches reciters from the API.
  ///
  /// Emits [RecitersLoading] before the request and either [RecitersLoaded]
  /// on success or [RecitersError] on failure.
  Future<void> load() async {
    emit(const RecitersLoading());
    try {
      final reciters = await _client.fetchReciters(
        allowedCodes: _allowedReciters,
        requiredType: 'versebyverse',
        requiredFormat: 'audio',
      );
      emit(RecitersLoaded(reciters));
    } catch (_) {
      emit(const RecitersError('Failed to load reciters.'));
    }
  }
}
