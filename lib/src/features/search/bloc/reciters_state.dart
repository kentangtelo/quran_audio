import 'package:quran_music/src/data/models/reciter_edition_model.dart';

abstract class RecitersState {
  const RecitersState();
}

class RecitersInitial extends RecitersState {
  const RecitersInitial();
}

class RecitersLoading extends RecitersState {
  const RecitersLoading();
}

///
class RecitersLoaded extends RecitersState {
  final List<ReciterEditionModel> reciters;

  const RecitersLoaded(this.reciters);
}

///
class RecitersError extends RecitersState {
  final String message;

  const RecitersError(this.message);
}
