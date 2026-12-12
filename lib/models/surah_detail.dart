import 'ayah.dart';
import 'surah.dart';

/// سورة كاملة: بياناتها + آياتها + اسم القارئ اللي جابت معاه النص.
class SurahDetail {
  const SurahDetail({
    required this.surah,
    required this.ayahs,
    required this.reciterName,
  });

  final Surah surah;
  final List<Ayah> ayahs;
  final String reciterName;

  factory SurahDetail.fromJson(Map<String, dynamic> json) {
    final List<dynamic> ayahsJson =
        json['ayahs'] as List<dynamic>? ?? const <dynamic>[];
    final Object? edition = json['edition'];
    return SurahDetail(
      surah: Surah.fromJson(json),
      ayahs: ayahsJson
          .whereType<Map<String, dynamic>>()
          .map(Ayah.fromJson)
          .toList(growable: false),
      reciterName: edition is Map<String, dynamic>
          ? (edition['name'] as String? ?? '').trim()
          : '',
    );
  }
}
