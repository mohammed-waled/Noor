/// نتيجة بحث عن آية في المصحف.
class AyahSearchResult {
  const AyahSearchResult({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.text,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String text;

  String get id => '$surahNumber:$ayahNumber';

  factory AyahSearchResult.fromJson(Map<String, dynamic> json) {
    final Object? surah = json['surah'];
    final Map<String, dynamic> surahMap =
        surah is Map<String, dynamic> ? surah : const <String, dynamic>{};
    return AyahSearchResult(
      surahNumber: surahMap['number'] as int? ?? 0,
      surahName: (surahMap['name'] as String? ?? '').trim(),
      ayahNumber: json['numberInSurah'] as int? ?? 0,
      text: (json['text'] as String? ?? '').replaceAll('\ufeff', '').trim(),
    );
  }
}
