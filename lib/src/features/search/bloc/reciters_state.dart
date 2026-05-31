import 'package:quran_music/src/data/models/reciter_edition_model.dart';

/// Base class for all reciters UI states managed by [RecitersCubit].
abstract class RecitersState {
  const RecitersState();
}

/// Initial state before any reciter data has been fetched.
class RecitersInitial extends RecitersState {
  const RecitersInitial();
}

/// The reciters list is currently being fetched from the API.
class RecitersLoading extends RecitersState {
  const RecitersLoading();
}

/// Reciters have been successfully loaded.
///
/// [reciters] contains the list of [ReciterEditionModel] filtered to allowed
/// Arabic verse-by-verse editions.
class RecitersLoaded extends RecitersState {
  /// The loaded reciter editions.
  final List<ReciterEditionModel> reciters;

  const RecitersLoaded(this.reciters);
}

/// An error occurred while loading the reciters list.
///
/// [message] contains a human-readable description of the failure.
class RecitersError extends RecitersState {
  /// Error description.
  final String message;

  const RecitersError(this.message);
}
