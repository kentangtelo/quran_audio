import 'package:quran_music/src/data/models/surah_model.dart';

abstract class SurahsState {
  const SurahsState();
}

class SurahsInitial extends SurahsState {
  const SurahsInitial();
}

class SurahsLoading extends SurahsState {
  const SurahsLoading();
}

///
class SurahsLoaded extends SurahsState {
  final List<SurahModel> surahs;

  const SurahsLoaded(this.surahs);
}

///
class SurahsError extends SurahsState {
  final String message;

  const SurahsError(this.message);
}
