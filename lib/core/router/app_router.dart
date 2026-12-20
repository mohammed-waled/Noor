import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/surah.dart';
import '../../providers/app_providers.dart';
import '../../screens/bookmarks/bookmarks_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/reader/surah_reader_screen.dart';
import '../../screens/search/ayah_search_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/surahs/surahs_screen.dart';
import '../constants/app_routes.dart';
import '../state/app_session.dart';

/// الراوتر: 7 مسارات + guard بـredirect يمنع الدخول قبل الإعداد الأول.
/// الشاشة الأولى هي السبلاك، وبعدها الراوتر هو اللي بيقرّر فين يروح.
GoRouter buildAppRouter(Ref ref) {
  final AppSession session = ref.read(appSessionProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (BuildContext context, GoRouterState state) {
      // السبلاك بتعدّي من غير أي تحويل، هي اللي بتقرّر بعدها.
      if (state.matchedLocation == AppRoutes.splash) {
        return null;
      }
      final bool isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      if (!session.onboardingDone) {
        return isOnboarding ? null : AppRoutes.onboarding;
      }
      if (isOnboarding) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (BuildContext context, GoRouterState state) =>
            const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.surahs,
        name: 'surahs',
        builder: (BuildContext context, GoRouterState state) =>
            const SurahsScreen(),
      ),
      GoRoute(
        path: AppRoutes.reader,
        name: 'reader',
        builder: (BuildContext context, GoRouterState state) {
          final int surahNumber =
              int.tryParse(state.pathParameters['number'] ?? '') ?? 1;
          final Object? extra = state.extra;
          final int? ayahNumber =
              int.tryParse(state.uri.queryParameters['ayah'] ?? '');
          return SurahReaderScreen(
            surahNumber: surahNumber,
            initialSurah: extra is Surah ? extra : null,
            initialAyahNumber: ayahNumber,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        builder: (BuildContext context, GoRouterState state) =>
            const AyahSearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookmarks,
        name: 'bookmarks',
        builder: (BuildContext context, GoRouterState state) =>
            const BookmarksScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsScreen(),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) {
      return Scaffold(
        body: Center(
          child: Text('الصفحة مش موجودة', style: Theme.of(context).textTheme.titleMedium),
        ),
      );
    },
  );
}
