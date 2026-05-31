/// Data model representing a single ayah (verse) from the Quran API.
///
/// Contains the global ayah [number], its position [numberInSurah] within the
/// chapter, and the Arabic [text] of the verse.
class AyahModel {
  /// Global sequential number of the ayah across the entire Quran.
  final int number;

  /// The ayah's position (1-indexed) within its surah.
  final int numberInSurah;

  /// Arabic text of the ayah, typically including diacritics.
  final String text;

  const AyahModel({
    required this.number,
    required this.numberInSurah,
    required this.text,
  });

  /// Creates an [AyahModel] from a JSON map returned by the alquran.cloud API.
  factory AyahModel.fromJson(Map<String, dynamic> json) {
    return AyahModel(
      number: json['number'] as int,
      numberInSurah: json['numberInSurah'] as int? ?? 0,
      text: json['text'] as String? ?? '',
    );
  }
}
