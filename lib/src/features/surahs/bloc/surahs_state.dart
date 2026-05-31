import 'package:quran_music/src/data/models/surah_model.dart';

/// Base class for all surah list UI states managed by [SurahsCubit].
abstract class SurahsState {
  const SurahsState();
}

/// Initial state before any surah data has been fetched.
class SurahsInitial extends SurahsState {
  const SurahsInitial();
}

/// The surahs list is currently being fetched from the API.
class SurahsLoading extends SurahsState {
  const SurahsLoading();
}

/// Surahs have been successfully loaded.
///
/// [surahs] contains all 114 [SurahModel] entries.
class SurahsLoaded extends SurahsState {
  /// The loaded list of surahs.
  final List<SurahModel> surahs;

  const SurahsLoaded(this.surahs);
}

/// An error occurred while loading the surahs list.
///
/// [message] contains a human-readable description of the failure.
class SurahsError extends SurahsState {
  /// Error description.
  final String message;

  const SurahsError(this.message);
}
