import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/api_failure.dart';
import '../../models/ayah.dart';
import '../../models/bookmark.dart';
import '../../models/last_read.dart';
import '../../models/surah.dart';
import '../../models/surah_detail.dart';
import '../../providers/app_providers.dart';
import '../../providers/bookmarks_provider.dart';
import '../../providers/last_read_provider.dart';
import '../../providers/quran_providers.dart';
import '../../providers/settings_provider.dart';
import '../../services/audio_controller.dart';
import '../../widgets/async_states.dart';
import '../../widgets/audio_bar.dart';
import '../../widgets/ayah_card.dart';

/// شاشة قراءة السورة: تحميل بالصفحات (pagination) + تلاوة + حفظ الآيات.
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialSurah,
    this.initialAyahNumber,
  });

  final int surahNumber;
  final Surah? initialSurah;
  final int? initialAyahNumber;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  static const int _pageSize = 20;

  final ScrollController _scrollController = ScrollController();
  late final SurahRequest _request;
  late int _startIndex;
  late int _visibleCount;

  @override
  void initState() {
    super.initState();
    _request = SurahRequest(
      surahNumber: widget.surahNumber,
      reciterId: ref.read(settingsProvider).reciterId,
    );
    final int? target = widget.initialAyahNumber;
    _startIndex = target == null ? 0 : (target - 1).clamp(0, 6235);
    _visibleCount = target == null ? _pageSize : _pageSize * 2;
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _saveLastRead());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _saveLastRead() {
    if (!mounted) {
      return;
    }
    final SurahDetail? detail = ref.read(surahDetailProvider(_request)).valueOrNull;
    final Surah? surah = detail?.surah ?? widget.initialSurah;
    if (surah == null) {
      return;
    }
    ref.read(lastReadProvider.notifier).save(
          LastRead(
            surahNumber: surah.number,
            surahName: surah.name,
            ayahNumber: widget.initialAyahNumber ?? 1,
          ),
        );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 240) {
      return;
    }
    final SurahDetail? detail = ref.read(surahDetailProvider(_request)).valueOrNull;
    if (detail == null || !_canLoadMore(detail)) {
      return;
    }
    _loadMore(detail);
  }

  bool _canLoadMore(SurahDetail detail) =>
      _startIndex + _visibleCount < detail.ayahs.length;

  void _loadMore(SurahDetail detail) {
    setState(() {
      _visibleCount = math.min(
        _visibleCount + _pageSize,
        detail.ayahs.length - _startIndex,
      );
    });
  }

  void _loadPrevious() {
    if (_startIndex == 0) {
      return;
    }
    setState(() {
      final int previousStart = math.max(0, _startIndex - _pageSize);
      _visibleCount += _startIndex - previousStart;
      _startIndex = previousStart;
    });
  }

  void _playAyah(Ayah ayah, SurahDetail detail, AudioController audio) {
    final String? url = ayah.audioUrl;
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('التلاوة مش متاحة للآية دي.')),
      );
      return;
    }
    audio.toggle(
      url: url,
      title: '${detail.surah.name} • آية ${ayah.numberInSurah}',
    );
  }

  void _toggleBookmark(Ayah ayah, SurahDetail detail, bool isBookmarked) {
    ref.read(bookmarksProvider.notifier).toggle(
          Bookmark(
            surahNumber: detail.surah.number,
            surahName: detail.surah.name,
            ayahNumber: ayah.numberInSurah,
            text: ayah.text,
            savedAt: DateTime.now(),
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          isBookmarked ? 'الآية اتشالت من المحفوظات' : 'الآية اتحفظت في المحفوظات',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<SurahDetail> detailAsync =
        ref.watch(surahDetailProvider(_request));
    final SettingsState settings = ref.watch(settingsProvider);
    final List<Bookmark> bookmarks = ref.watch(bookmarksProvider);
    final AudioController audio = ref.watch(audioControllerProvider);
    final Surah? surah = detailAsync.valueOrNull?.surah ?? widget.initialSurah;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              surah?.name ?? 'السورة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (surah != null)
              Text(
                '${surah.numberOfAyahs} آية • ${surah.revelationLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      body: detailAsync.when(
        loading: () => const LoadingView(message: 'بيتم تحميل الآيات...'),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: error is ApiFailure
              ? error.message
              : 'مش قادر يحمّل السورة. جرّب تاني.',
          onRetry: () => ref.invalidate(surahDetailProvider(_request)),
        ),
        data: (SurahDetail detail) => _buildContent(
          detail: detail,
          settings: settings,
          bookmarks: bookmarks,
          audio: audio,
        ),
      ),
    );
  }

  Widget _buildContent({
    required SurahDetail detail,
    required SettingsState settings,
    required List<Bookmark> bookmarks,
    required AudioController audio,
  }) {
    final int total = detail.ayahs.length;
    final int start = _startIndex.clamp(0, math.max(0, total - 1));
    final int visible = _visibleCount.clamp(0, total - start);
    final List<Ayah> ayahs =
        detail.ayahs.sublist(start, start + visible).toList(growable: false);
    final bool canLoadMore = start + visible < total;
    final bool canLoadPrevious = start > 0;
    final bool hasAudio = audio.currentUrl != null;
    final int ayahOffset = 1 + (canLoadPrevious ? 1 : 0);

    return Stack(
      children: <Widget>[
        ListView.builder(
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(16, 12, 16, hasAudio ? 108 : 24),
          itemCount:
              ayahOffset + ayahs.length + (canLoadMore ? 1 : 0),
          itemBuilder: (BuildContext context, int index) {
            if (index == 0) {
              return _SurahHeader(
                detail: detail,
                firstAyahNumber: ayahs.isEmpty ? 1 : ayahs.first.numberInSurah,
                lastAyahNumber: ayahs.isEmpty ? 1 : ayahs.last.numberInSurah,
                loadedCount: start + visible,
              );
            }
            if (canLoadPrevious && index == 1) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton.icon(
                  onPressed: _loadPrevious,
                  icon: const Icon(Icons.expand_less_rounded),
                  label: Text('تحميل الآيات اللي قبل ($start آية)'),
                ),
              );
            }
            if (index == ayahOffset + ayahs.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                ),
              );
            }
            final Ayah ayah = ayahs[index - ayahOffset];
            final bool isBookmarked = bookmarks.any(
              (Bookmark bookmark) =>
                  bookmark.surahNumber == detail.surah.number &&
                  bookmark.ayahNumber == ayah.numberInSurah,
            );
            final bool isCurrent = audio.isCurrentUrl(ayah.audioUrl);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AyahCard(
                ayah: ayah,
                fontScale: settings.fontScale,
                isBookmarked: isBookmarked,
                isPlaying: isCurrent && audio.isPlaying,
                isLoadingAudio: isCurrent && audio.isLoading,
                highlighted: widget.initialAyahNumber == ayah.numberInSurah,
                onPlay: () => _playAyah(ayah, detail, audio),
                onToggleBookmark: () =>
                    _toggleBookmark(ayah, detail, isBookmarked),
              ),
            );
          },
        ),
        if (hasAudio)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: AudioBar(
              title: audio.currentTitle,
              isPlaying: audio.isPlaying,
              isLoading: audio.isLoading,
              error: audio.error,
              onToggle: () {
                final String? url = audio.currentUrl;
                if (url == null) {
                  return;
                }
                audio.toggle(url: url, title: audio.currentTitle);
              },
              onClose: audio.stop,
            ),
          ),
      ],
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({
    required this.detail,
    required this.firstAyahNumber,
    required this.lastAyahNumber,
    required this.loadedCount,
  });

  final SurahDetail detail;
  final int firstAyahNumber;
  final int lastAyahNumber;
  final int loadedCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int total = detail.ayahs.length;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        children: <Widget>[
          Text(
            detail.surah.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${detail.surah.revelationLabel} • ${detail.surah.numberOfAyahs} آية'
            '${detail.reciterName.isEmpty ? '' : ' • ${detail.reciterName}'}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : loadedCount / total,
              minHeight: 6,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'المعروض من الآية $firstAyahNumber إلى $lastAyahNumber '
            'من إجمالي $total',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
