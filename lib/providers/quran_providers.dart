import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/audio_edition.dart';
import '../models/ayah_search_result.dart';
import '../models/prayer_times.dart';
import '../models/surah.dart';
import '../models/surah_detail.dart';
import 'app_providers.dart';
import 'settings_provider.dart';

/// مفتاح طلب السورة: رقمها + القارئ، عشان كل قارئ ليه كاش لوحده.
@immutable
class SurahRequest {
  const SurahRequest({required this.surahNumber, required this.reciterId});

  final int surahNumber;
  final String reciterId;

  @override
  bool operator ==(Object other) {
    return other is SurahRequest &&
        other.surahNumber == surahNumber &&
        other.reciterId == reciterId;
  }

  @override
  int get hashCode => Object.hash(surahNumber, reciterId);
}

final FutureProvider<List<Surah>> surahsProvider =
    FutureProvider<List<Surah>>(
  (Ref ref) => ref.watch(quranApiProvider).fetchSurahs(),
);

final FutureProvider<List<AudioEdition>> audioEditionsProvider =
    FutureProvider<List<AudioEdition>>(
  (Ref ref) => ref.watch(quranApiProvider).fetchAudioEditions(),
);

final FutureProviderFamily<SurahDetail, SurahRequest> surahDetailProvider =
    FutureProvider.family<SurahDetail, SurahRequest>(
  (Ref ref, SurahRequest request) => ref
      .watch(quranApiProvider)
      .fetchSurah(request.surahNumber, reciterId: request.reciterId),
);

/// مواقيت الصلاة لمدينة المستخدم؛ بترجع null بهدوء لو الخدمة مش متاحة.
final FutureProvider<PrayerTimes?> prayerTimesProvider =
    FutureProvider<PrayerTimes?>((Ref ref) async {
  final SettingsState settings = ref.watch(settingsProvider);
  try {
    return await ref.watch(prayerTimesServiceProvider).fetchByCity(
          city: settings.city,
          country: settings.country,
        );
  } catch (_) {
    return null;
  }
});

/// نتائج البحث في نص المصحف.
final FutureProviderFamily<List<AyahSearchResult>, String> ayahSearchProvider =
    FutureProvider.family<List<AyahSearchResult>, String>(
  (Ref ref, String query) => ref.watch(quranApiProvider).searchAyahs(query),
);
