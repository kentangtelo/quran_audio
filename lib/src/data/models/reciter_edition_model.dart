/// Data model representing a reciter edition from the Quran API.
///
/// Each edition describes a particular reciter's audio version including
/// their [identifier] code, display [name], [language], audio [format], and
/// [type] (e.g., `versebyverse`).
class ReciterEditionModel {
  /// Unique identifier code (e.g. `ar.alafasy`).
  final String identifier;

  /// English transliterated name of the reciter.
  final String englishName;

  /// Display name (typically Arabic script).
  final String name;

  /// Language code of the recitation (e.g. `ar`).
  final String language;

  /// Audio file format (e.g. `audio`).
  final String format;

  /// Edition type (e.g. `versebyverse` or `full`).
  final String type;

  const ReciterEditionModel({
    required this.identifier,
    required this.englishName,
    required this.name,
    required this.language,
    required this.format,
    required this.type,
  });

  /// Creates a [ReciterEditionModel] from a JSON map returned by the API.
  factory ReciterEditionModel.fromJson(Map<String, dynamic> json) {
    return ReciterEditionModel(
      identifier: json['identifier'] as String? ?? '',
      englishName: json['englishName'] as String? ?? '',
      name: json['name'] as String? ?? '',
      language: json['language'] as String? ?? '',
      format: json['format'] as String? ?? '',
      type: json['type'] as String? ?? '',
    );
  }
}
