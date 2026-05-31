/// Data model representing a surah (chapter) from the Quran API.
///
/// Stores the surah [number], [englishName], [englishNameTranslation],
/// [numberOfAyahs], and the Arabic [name].
class SurahModel {
  /// Sequential numeric identifier of the surah (1–114).
  final int number;

  /// English name of the surah (e.g. `Al-Fatiha`).
  final String englishName;

  /// English translation of the surah name (e.g. `The Opener`).
  final String englishNameTranslation;

  /// Total number of ayahs in this surah.
  final int numberOfAyahs;

  /// Arabic name of the surah.
  final String name;

  const SurahModel({
    required this.number,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.name,
  });

  /// Creates a [SurahModel] from a JSON map returned by the alquran.cloud API.
  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      number: json['number'] as int,
      englishName: json['englishName'] as String? ?? '',
      englishNameTranslation: json['englishNameTranslation'] as String? ?? '',
      numberOfAyahs: json['numberOfAyahs'] as int? ?? 0,
      name: json['name'] as String? ?? '',
    );
  }
}
