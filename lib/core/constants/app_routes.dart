/// كل مسارات التطبيق في مكان واحد.
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String surahs = '/surahs';
  static const String reader = '/surahs/:number';
  static const String search = '/search';
  static const String bookmarks = '/bookmarks';
  static const String settings = '/settings';

  static String surahReader(int surahNumber, {int? ayahNumber}) {
    final String base = '/surahs/$surahNumber';
    return ayahNumber == null ? base : '$base?ayah=$ayahNumber';
  }
}
