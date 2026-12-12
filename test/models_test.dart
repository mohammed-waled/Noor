import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/models/ayah.dart';
import 'package:noor_quran/models/bookmark.dart';
import 'package:noor_quran/models/surah.dart';
import 'package:noor_quran/models/surah_detail.dart';

void main() {
  group('Surah.fromJson', () {
    test('بيقرأ بيانات السورة ويعرف النوع', () {
      final Surah surah = Surah.fromJson(<String, dynamic>{
        'number': 2,
        'name': 'سُورَةُ البَقَرَةِ',
        'englishName': 'Al-Baqara',
        'englishNameTranslation': 'The Cow',
        'numberOfAyahs': 286,
        'revelationType': 'Medinan',
      });

      expect(surah.number, 2);
      expect(surah.numberOfAyahs, 286);
      expect(surah.isMeccan, isFalse);
      expect(surah.revelationLabel, 'مدنية');
    });
  });

  group('Ayah.fromJson', () {
    test('بيشيل BOM من نص الآية وبيقرأ رابط الصوت', () {
      final Ayah ayah = Ayah.fromJson(<String, dynamic>{
        'number': 8,
        'text': '\ufeffبِسْمِ ٱللَّهِ',
        'numberInSurah': 1,
        'audio': 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/8.mp3',
        'juz': 1,
        'page': 2,
        'sajda': false,
      });

      expect(ayah.text, 'بِسْمِ ٱللَّهِ');
      expect(ayah.numberInSurah, 1);
      expect(ayah.audioUrl, contains('ar.alafasy'));
      expect(ayah.sajda, isFalse);
    });
  });

  group('SurahDetail.fromJson', () {
    test('بيجمع السورة وآياتها واسم القارئ', () {
      final SurahDetail detail = SurahDetail.fromJson(<String, dynamic>{
        'number': 1,
        'name': 'سُورَةُ ٱلْفَاتِحَةِ',
        'numberOfAyahs': 2,
        'revelationType': 'Meccan',
        'edition': <String, dynamic>{'name': 'مشاري العفاسي'},
        'ayahs': <dynamic>[
          <String, dynamic>{'numberInSurah': 1, 'text': 'آية أولى'},
          <String, dynamic>{'numberInSurah': 2, 'text': 'آية تانية'},
        ],
      });

      expect(detail.surah.number, 1);
      expect(detail.ayahs.length, 2);
      expect(detail.reciterName, 'مشاري العفاسي');
    });
  });

  group('Bookmark', () {
    test('بيرجع من الـJSON زي ما اتخزن', () {
      final Bookmark bookmark = Bookmark(
        surahNumber: 36,
        surahName: 'يس',
        ayahNumber: 12,
        text: 'نص الآية',
        savedAt: DateTime(2026, 12, 12),
      );

      final Bookmark restored = Bookmark.fromJson(bookmark.toJson());

      expect(restored.id, '36:12');
      expect(restored.surahName, 'يس');
      expect(restored.text, 'نص الآية');
      expect(restored.savedAt, bookmark.savedAt);
    });
  });
}
