/// بيانات سورة واحدة زي ما بترجع من قائمة السور.
class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  final int number;
  final String name;
  final String englishName;
  final String englishNameTranslation;
  final int numberOfAyahs;
  final String revelationType;

  bool get isMeccan => revelationType == 'Meccan';

  String get revelationLabel => isMeccan ? 'مكية' : 'مدنية';

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: json['number'] as int? ?? 0,
      name: (json['name'] as String? ?? '').trim(),
      englishName: (json['englishName'] as String? ?? '').trim(),
      englishNameTranslation:
          (json['englishNameTranslation'] as String? ?? '').trim(),
      numberOfAyahs: json['numberOfAyahs'] as int? ?? 0,
      revelationType: (json['revelationType'] as String? ?? '').trim(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'number': number,
        'name': name,
        'englishName': englishName,
        'englishNameTranslation': englishNameTranslation,
        'numberOfAyahs': numberOfAyahs,
        'revelationType': revelationType,
      };
}
