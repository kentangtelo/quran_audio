class ReciterEditionModel {
  final String identifier;
  final String englishName;
  final String name;
  final String language;
  final String format;
  final String type;

  const ReciterEditionModel({
    required this.identifier,
    required this.englishName,
    required this.name,
    required this.language,
    required this.format,
    required this.type,
  });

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
