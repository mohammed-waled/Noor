/// آية واحدة مع رابط تلاوتها.
class Ayah {
  const Ayah({
    required this.number,
    required this.numberInSurah,
    required this.text,
    required this.audioUrl,
    required this.juz,
    required this.page,
    required this.sajda,
  });

  final int number;
  final int numberInSurah;
  final String text;
  final String? audioUrl;
  final int juz;
  final int page;
  final bool sajda;

  factory Ayah.fromJson(Map<String, dynamic> json) {
    final String rawText = json['text'] as String? ?? '';
    return Ayah(
      number: json['number'] as int? ?? 0,
      numberInSurah: json['numberInSurah'] as int? ?? 0,
      text: rawText.replaceAll('\ufeff', '').trim(),
      audioUrl: json['audio'] as String?,
      juz: json['juz'] as int? ?? 0,
      page: json['page'] as int? ?? 0,
      sajda: json['sajda'] is bool && json['sajda'] as bool,
    );
  }
}
