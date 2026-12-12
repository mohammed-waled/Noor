import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bookmark.dart';
import '../services/prefs_service.dart';
import 'app_providers.dart';

class BookmarksNotifier extends StateNotifier<List<Bookmark>> {
  BookmarksNotifier(this._prefs) : super(_prefs.loadBookmarks());

  final PrefsService _prefs;

  bool contains({required int surahNumber, required int ayahNumber}) {
    return state.any(
      (Bookmark bookmark) =>
          bookmark.surahNumber == surahNumber &&
          bookmark.ayahNumber == ayahNumber,
    );
  }

  Future<void> toggle(Bookmark bookmark) async {
    final bool exists = contains(
      surahNumber: bookmark.surahNumber,
      ayahNumber: bookmark.ayahNumber,
    );
    final List<Bookmark> next = exists
        ? state.where((Bookmark item) => item.id != bookmark.id).toList()
        : <Bookmark>[bookmark, ...state];
    state = next;
    await _prefs.saveBookmarks(next);
  }

  Future<void> remove(String id) async {
    final List<Bookmark> next =
        state.where((Bookmark item) => item.id != id).toList();
    state = next;
    await _prefs.saveBookmarks(next);
  }
}

final StateNotifierProvider<BookmarksNotifier, List<Bookmark>>
    bookmarksProvider =
    StateNotifierProvider<BookmarksNotifier, List<Bookmark>>(
  (Ref ref) => BookmarksNotifier(ref.watch(prefsProvider)),
);
