import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quran_music/src/data/datasources/quran_api_client.dart';
import 'package:quran_music/src/features/search/bloc/reciters_state.dart';

///
class RecitersCubit extends Cubit<RecitersState> {
  RecitersCubit(this._client) : super(const RecitersInitial());

  final QuranApiClient _client;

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

  ///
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
