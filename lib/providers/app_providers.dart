import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/router/app_router.dart';
import '../core/state/app_session.dart';
import '../services/audio_controller.dart';
import '../services/prayer_times_service.dart';
import '../services/prefs_service.dart';
import '../services/quran_api_service.dart';

/// بيتعمله override في main بعد تحميل التخزين المحلي.
final Provider<PrefsService> prefsProvider = Provider<PrefsService>(
  (Ref ref) => throw UnimplementedError('prefsProvider لازم يتعمله override'),
);

/// بيتعمله override في main بحالة الإعداد الأول.
final Provider<AppSession> appSessionProvider = Provider<AppSession>(
  (Ref ref) => throw UnimplementedError('appSessionProvider لازم يتعمله override'),
);

final Provider<QuranApiService> quranApiProvider =
    Provider<QuranApiService>((Ref ref) => QuranApiService());

final Provider<PrayerTimesService> prayerTimesServiceProvider =
    Provider<PrayerTimesService>((Ref ref) => PrayerTimesService());

final Provider<GoRouter> routerProvider =
    Provider<GoRouter>((Ref ref) => buildAppRouter(ref));

final ChangeNotifierProvider<AudioController> audioControllerProvider =
    ChangeNotifierProvider<AudioController>((Ref ref) {
  final AudioController controller = AudioController();
  ref.onDispose(controller.dispose);
  return controller;
});
