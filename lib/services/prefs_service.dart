import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/bookmark.dart';
import '../models/last_read.dart';

/// كل التخزين المحلي في مكان واحد فوق shared_preferences.
class PrefsService {
  PrefsService(this._prefs);

  final SharedPreferences _prefs;

  static const String _kOnboardingDone = 'noor.onboarding_done';
  static const String _kThemeMode = 'noor.theme_mode';
  static const String _kFontScale = 'noor.font_scale';
  static const String _kReciterId = 'noor.reciter_id';
  static const String _kReciterName = 'noor.reciter_name';
  static const String _kBookmarks = 'noor.bookmarks';
  static const String _kLastRead = 'noor.last_read';
  static const String _kCity = 'noor.city';
  static const String _kCountry = 'noor.country';

  bool get onboardingDone => _prefs.getBool(_kOnboardingDone) ?? false;

  Future<void> setOnboardingDone(bool value) =>
      _prefs.setBool(_kOnboardingDone, value);

  String get themeModeName => _prefs.getString(_kThemeMode) ?? 'system';

  Future<void> setThemeModeName(String value) =>
      _prefs.setString(_kThemeMode, value);

  double get fontScale => _prefs.getDouble(_kFontScale) ?? 1.0;

  Future<void> setFontScale(double value) => _prefs.setDouble(_kFontScale, value);

  String get reciterId => _prefs.getString(_kReciterId) ?? 'ar.alafasy';

  String get reciterName =>
      _prefs.getString(_kReciterName) ?? 'مشاري العفاسي';

  Future<void> setReciter({required String id, required String name}) async {
    await _prefs.setString(_kReciterId, id);
    await _prefs.setString(_kReciterName, name);
  }

  String get city => _prefs.getString(_kCity) ?? 'كفر الشيخ';

  String get country => _prefs.getString(_kCountry) ?? 'Egypt';

  Future<void> setCity({required String city, required String country}) async {
    await _prefs.setString(_kCity, city);
    await _prefs.setString(_kCountry, country);
  }

  List<Bookmark> loadBookmarks() {
    final String? raw = _prefs.getString(_kBookmarks);
    if (raw == null || raw.isEmpty) {
      return const <Bookmark>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <Bookmark>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Bookmark.fromJson)
          .toList();
    } on FormatException {
      return const <Bookmark>[];
    }
  }

  Future<void> saveBookmarks(List<Bookmark> bookmarks) {
    final List<Map<String, dynamic>> json =
        bookmarks.map((Bookmark bookmark) => bookmark.toJson()).toList();
    return _prefs.setString(_kBookmarks, jsonEncode(json));
  }

  LastRead? loadLastRead() {
    final String? raw = _prefs.getString(_kLastRead);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? LastRead.fromJson(decoded) : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> saveLastRead(LastRead lastRead) =>
      _prefs.setString(_kLastRead, jsonEncode(lastRead.toJson()));
}
