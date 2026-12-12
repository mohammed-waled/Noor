/// آية محفوظة عند المستخدم.
class Bookmark {
  const Bookmark({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.text,
    required this.savedAt,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String text;
  final DateTime savedAt;

  String get id => '$surahNumber:$ayahNumber';

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      surahNumber: json['surahNumber'] as int? ?? 0,
      surahName: (json['surahName'] as String? ?? '').trim(),
      ayahNumber: json['ayahNumber'] as int? ?? 0,
      text: (json['text'] as String? ?? '').trim(),
      savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'surahNumber': surahNumber,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        'text': text,
        'savedAt': savedAt.toIso8601String(),
      };
}
