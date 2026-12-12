import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/prefs_service.dart';
import 'app_providers.dart';

@immutable
class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.fontScale,
    required this.reciterId,
    required this.reciterName,
    required this.city,
    required this.country,
  });

  final ThemeMode themeMode;
  final double fontScale;
  final String reciterId;
  final String reciterName;
  final String city;
  final String country;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? fontScale,
    String? reciterId,
    String? reciterName,
    String? city,
    String? country,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      fontScale: fontScale ?? this.fontScale,
      reciterId: reciterId ?? this.reciterId,
      reciterName: reciterName ?? this.reciterName,
      city: city ?? this.city,
      country: country ?? this.country,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._prefs)
      : super(
          SettingsState(
            themeMode: _parseThemeMode(_prefs.themeModeName),
            fontScale: _prefs.fontScale,
            reciterId: _prefs.reciterId,
            reciterName: _prefs.reciterName,
            city: _prefs.city,
            country: _prefs.country,
          ),
        );

  final PrefsService _prefs;

  static ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _themeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) {
      return;
    }
    state = state.copyWith(themeMode: mode);
    await _prefs.setThemeModeName(_themeModeName(mode));
  }

  Future<void> setFontScale(double value) async {
    final double clamped = value.clamp(0.85, 1.6);
    if (state.fontScale == clamped) {
      return;
    }
    state = state.copyWith(fontScale: clamped);
    await _prefs.setFontScale(clamped);
  }

  Future<void> setCity({required String city, required String country}) async {
    if (state.city == city && state.country == country) {
      return;
    }
    state = state.copyWith(city: city, country: country);
    await _prefs.setCity(city: city, country: country);
  }

  Future<void> setReciter({required String id, required String name}) async {
    if (state.reciterId == id) {
      return;
    }
    state = state.copyWith(reciterId: id, reciterName: name);
    await _prefs.setReciter(id: id, name: name);
  }
}

final StateNotifierProvider<SettingsNotifier, SettingsState> settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>(
  (Ref ref) => SettingsNotifier(ref.watch(prefsProvider)),
);
