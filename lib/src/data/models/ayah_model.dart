class AyahModel {
  final int number;
  final int numberInSurah;
  final String text;

  const AyahModel({
    required this.number,
    required this.numberInSurah,
    required this.text,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json) {
    return AyahModel(
      number: json['number'] as int,
      numberInSurah: json['numberInSurah'] as int? ?? 0,
      text: json['text'] as String? ?? '',
    );
  }
}
