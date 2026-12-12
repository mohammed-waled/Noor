/// آخر موضع قراءة محفوظ للمستخدم.
class LastRead {
  const LastRead({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;

  factory LastRead.fromJson(Map<String, dynamic> json) {
    return LastRead(
      surahNumber: json['surahNumber'] as int? ?? 1,
      surahName: (json['surahName'] as String? ?? '').trim(),
      ayahNumber: json['ayahNumber'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'surahNumber': surahNumber,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
      };
}
