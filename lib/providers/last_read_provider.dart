import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/last_read.dart';
import '../services/prefs_service.dart';
import 'app_providers.dart';

class LastReadNotifier extends StateNotifier<LastRead?> {
  LastReadNotifier(this._prefs) : super(_prefs.loadLastRead());

  final PrefsService _prefs;

  Future<void> save(LastRead lastRead) async {
    if (state != null &&
        state!.surahNumber == lastRead.surahNumber &&
        state!.ayahNumber == lastRead.ayahNumber) {
      return;
    }
    state = lastRead;
    await _prefs.saveLastRead(lastRead);
  }
}

final StateNotifierProvider<LastReadNotifier, LastRead?> lastReadProvider =
    StateNotifierProvider<LastReadNotifier, LastRead?>(
  (Ref ref) => LastReadNotifier(ref.watch(prefsProvider)),
);
