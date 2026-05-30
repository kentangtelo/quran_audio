class SurahModel {
  final int number;
  final String englishName;
  final String englishNameTranslation;
  final int numberOfAyahs;
  final String name;

  const SurahModel({
    required this.number,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.name,
  });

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
