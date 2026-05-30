class AyahModel {
  final int number;
  final int numberInSurah;

  const AyahModel({required this.number, required this.numberInSurah});

  factory AyahModel.fromJson(Map<String, dynamic> json) {
    return AyahModel(
      number: json['number'] as int,
      numberInSurah: json['numberInSurah'] as int? ?? 0,
    );
  }
}
