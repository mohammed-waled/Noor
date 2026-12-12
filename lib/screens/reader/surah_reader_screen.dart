import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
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
import '../../services/playback_policy.dart';
import '../../services/quran_api_service.dart';
import '../../widgets/async_states.dart';
import '../../widgets/green_header.dart';
import '../../widgets/ornaments.dart';

/// قراءة السورة: صفحة مصحف بإطار أرابيسك، مشغل صوت، وشريط أدوات.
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
  final Map<int, GlobalKey> _ayahKeys = <int, GlobalKey>{};
  late final SurahRequest _request;
  int _startIndex = 0;
  int _visibleCount = _pageSize;
  int _selectedAyah = 1;
  bool _continuous = false;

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
    _selectedAyah = target ?? 1;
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
            ayahNumber: _selectedAyah,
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
    if (detail == null || _startIndex + _visibleCount >= detail.ayahs.length) {
      return;
    }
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

  Ayah? _selectedIn(SurahDetail detail) {
    for (final Ayah ayah in detail.ayahs) {
      if (ayah.numberInSurah == _selectedAyah) {
        return ayah;
      }
    }
    return detail.ayahs.isEmpty ? null : detail.ayahs.first;
  }

  void _playSelected(SurahDetail detail, AudioController audio) {
    final Ayah? ayah = _selectedIn(detail);
    if (ayah == null) {
      return;
    }
    _playAyah(ayah, detail, audio);
  }

  void _playAyah(Ayah ayah, SurahDetail detail, AudioController audio) {
    final String? url = ayah.audioUrl;
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('التلاوة مش متاحة للآية دي.')),
      );
      return;
    }
    if (_continuous) {
      final List<AudioTrack> tracks = <AudioTrack>[
        for (final Ayah item in detail.ayahs)
          if (item.audioUrl != null)
            AudioTrack(
              url: item.audioUrl!,
              title: '${detail.surah.name} • الآية ${item.numberInSurah}',
              ayahNumber: item.numberInSurah,
            ),
      ];
      int startIndex = 0;
      for (int i = 0; i < tracks.length; i++) {
        if (tracks[i].ayahNumber == ayah.numberInSurah) {
          startIndex = i;
          break;
        }
      }
      audio.playContinuous(
        tracks: tracks,
        startIndex: startIndex,
        surahNumber: detail.surah.number,
      );
      return;
    }
    audio.toggle(
      url: url,
      title: '${detail.surah.name} • الآية ${ayah.numberInSurah}',
      ayahNumber: ayah.numberInSurah,
      surahNumber: detail.surah.number,
    );
  }

  Future<void> _togglePlayback(
    SurahDetail detail,
    AudioController audio,
  ) async {
    final PlaybackAction action = resolvePlaybackAction(
      isPlaying: audio.isPlaying,
      currentSurahNumber: audio.currentSurahNumber,
      surahNumber: detail.surah.number,
      hasCurrentAudio: audio.currentUrl != null,
      continuousMode: _continuous,
      audioIsContinuous: audio.isContinuous,
    );
    switch (action) {
      case PlaybackAction.pause:
        await audio.pause();
      case PlaybackAction.resume:
        await audio.resume();
      case PlaybackAction.startNew:
        _playSelected(detail, audio);
    }
  }

  void _onAyahTap(Ayah ayah, SurahDetail detail, AudioController audio) {
    setState(() => _selectedAyah = ayah.numberInSurah);
    _saveLastRead();
    _playAyah(ayah, detail, audio);
  }

  void _nextAyah(SurahDetail detail, AudioController audio) {
    final int total = detail.ayahs.length;
    final int? next = nextAyahNumber(current: _selectedAyah, total: total);
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('دي آخر آية في السورة.')),
      );
      return;
    }
    setState(() {
      _selectedAyah = next;
      final int index = next - 1;
      if (index >= _startIndex + _visibleCount) {
        _visibleCount = math.min(index - _startIndex + 5, total - _startIndex);
      }
    });
    _saveLastRead();
    final bool wasPlaying = audio.isPlaying || audio.currentUrl != null;
    if (_continuous || wasPlaying) {
      _playAyahAt(next, detail, audio);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? target = _ayahKeys[next]?.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.1,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  void _playAyahAt(int ayahNumber, SurahDetail detail, AudioController audio) {
    for (final Ayah item in detail.ayahs) {
      if (item.numberInSurah == ayahNumber) {
        _playAyah(item, detail, audio);
        return;
      }
    }
  }

  bool _isBookmarked(List<Bookmark> bookmarks, int ayahNumber) {
    return bookmarks.any(
      (Bookmark bookmark) =>
          bookmark.surahNumber == widget.surahNumber &&
          bookmark.ayahNumber == ayahNumber,
    );
  }

  void _toggleBookmark(SurahDetail detail, List<Bookmark> bookmarks) {
    final Ayah? ayah = _selectedIn(detail);
    if (ayah == null) {
      return;
    }
    final bool wasSaved = _isBookmarked(bookmarks, ayah.numberInSurah);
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
          wasSaved ? 'الآية اتشالت من المحفوظات' : 'الآية اتحفظت في المحفوظات',
        ),
      ),
    );
  }

  Future<void> _showTafsir(SurahDetail detail) async {
    final int ayahNumber = _selectedAyah;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext sheetContext) {
        return _TafsirSheet(
          surahNumber: detail.surah.number,
          surahName: detail.surah.name,
          ayahNumber: ayahNumber,
          api: ref.read(quranApiProvider),
        );
      },
    );
  }

  void _showMore(SurahDetail detail, List<Bookmark> bookmarks) {
    final Ayah? ayah = _selectedIn(detail);
    if (ayah == null) {
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: const Text('نسخ الآية'),
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: '${ayah.text}\n(${detail.surah.name} - ${ayah.numberInSurah})'),
                  );
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الآية اتنسخت')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.play_circle_outline_rounded),
                title: const Text('تشغيل من الآية دي'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _playSelected(detail, ref.read(audioControllerProvider));
                },
              ),
              ListTile(
                leading: const Icon(Icons.bookmark_border_rounded),
                title: Text(
                  _isBookmarked(bookmarks, ayah.numberInSurah)
                      ? 'شيل من المحفوظات'
                      : 'احفظ الآية',
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _toggleBookmark(detail, bookmarks);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<SurahDetail> detailAsync =
        ref.watch(surahDetailProvider(_request));
    final SettingsState settings = ref.watch(settingsProvider);
    final List<Bookmark> bookmarks = ref.watch(bookmarksProvider);
    final AudioController audio = ref.watch(audioControllerProvider);
    final Surah? surah = detailAsync.valueOrNull?.surah ?? widget.initialSurah;

    return Scaffold(
      body: Column(
        children: <Widget>[
          GreenHeader(
            title: surah?.name ?? 'السورة',
            subtitle: surah == null
                ? null
                : '${surah.numberOfAyahs} آية • ${surah.revelationLabel}',
            compact: true,
            leading: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'رجوع',
              icon: const Icon(Icons.arrow_forward_rounded, size: 22),
            ),
            trailing: IconButton(
              onPressed: () {
                final SurahDetail? detail = detailAsync.valueOrNull;
                if (detail != null) {
                  _toggleBookmark(detail, bookmarks);
                }
              },
              tooltip: 'حفظ',
              icon: const Icon(Icons.bookmark_border_rounded, size: 22),
            ),
          ),
          Expanded(
            child: detailAsync.when(
              loading: () => const LoadingView(message: 'بيتم تحميل الآيات...'),
              error: (Object error, StackTrace stackTrace) => ErrorView(
                message: error is ApiFailure
                    ? error.message
                    : 'مش قادر يحمّل السورة. جرّب تاني.',
                onRetry: () => ref.invalidate(surahDetailProvider(_request)),
              ),
              data: (SurahDetail detail) => Column(
                children: <Widget>[
                  _ModeSwitch(
                    continuous: _continuous,
                    onChanged: (bool value) {
                      setState(() => _continuous = value);
                      _scrollController.jumpTo(0);
                    },
                  ),
                  Expanded(
                    child: _continuous
                        ? _buildContinuous(
                            detail: detail,
                            settings: settings,
                            audio: audio,
                          )
                        : _buildPage(
                            detail: detail,
                            settings: settings,
                            bookmarks: bookmarks,
                            audio: audio,
                          ),
                  ),
                  _AudioPlayer(
                    audio: audio,
                    onToggle: () => _togglePlayback(detail, audio),
                  ),
                  _ReaderToolbar(
                    isBookmarked: _isBookmarked(bookmarks, _selectedAyah),
                    onMore: () => _showMore(detail, bookmarks),
                    onSave: () => _toggleBookmark(detail, bookmarks),
                    onNext: () => _nextAyah(detail, audio),
                    onTafsir: () => _showTafsir(detail),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage({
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
    final int offset = 1 + (canLoadPrevious ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      itemCount: offset + ayahs.length + (canLoadMore ? 1 : 0),
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return _BasmalaCard(detail: detail);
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
        if (index == offset + ayahs.length) {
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
        final Ayah ayah = ayahs[index - offset];
        final bool isSelected = ayah.numberInSurah == _selectedAyah ||
            audio.isCurrentAyah(ayah.numberInSurah);
        final bool isCurrent = audio.isCurrentUrl(ayah.audioUrl);
        return _AyahRow(
          key: _ayahKeys.putIfAbsent(ayah.numberInSurah, GlobalKey.new),
          ayah: ayah,
          fontScale: settings.fontScale,
          selected: isSelected,
          playing: isCurrent && audio.isPlaying,
          bookmarked: bookmarks.any(
            (Bookmark bookmark) =>
                bookmark.surahNumber == detail.surah.number &&
                bookmark.ayahNumber == ayah.numberInSurah,
          ),
          onTap: () => _onAyahTap(ayah, detail, audio),
        );
      },
    );
  }

  Widget _buildContinuous({
    required SurahDetail detail,
    required SettingsState settings,
    required AudioController audio,
  }) {
    final int? activeAyah =
        audio.currentUrl != null ? audio.currentAyahNumber : _selectedAyah;
    final List<InlineSpan> spans = <InlineSpan>[];
    for (final Ayah ayah in detail.ayahs) {
      final bool active = activeAyah == ayah.numberInSurah;
      spans.add(
        TextSpan(
          text: '${ayah.text} ',
          style: AppTheme.quranStyle(
            fontScale: settings.fontScale,
            color: Theme.of(context).colorScheme.onSurface,
          ).copyWith(
            background: active
                ? (Paint()
                  ..color = AppColors.gold.withValues(alpha: 0.28))
                : null,
          ),
        ),
      );
      spans.add(
        TextSpan(
          text: ' ﴿${_arabicNumber(ayah.numberInSurah)}﴾ ',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 21 * settings.fontScale,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text.rich(
            TextSpan(children: spans),
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              detail.reciterName.isEmpty
                  ? 'تلاوة: ${detail.surah.englishName}'
                  : 'تلاوة: ${detail.reciterName}',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 11.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _arabicNumber(int number) {
    const List<String> digits = <String>[
      '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
    ];
    return number
        .toString()
        .split('')
        .map((String char) => digits[int.parse(char)])
        .join();
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.continuous, required this.onChanged});

  final bool continuous;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ModeChip(
              label: 'آية بآية',
              icon: Icons.view_agenda_outlined,
              selected: !continuous,
              onTap: () => onChanged(false),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ModeChip(
              label: 'السورة كاملة',
              icon: Icons.menu_book_rounded,
              selected: continuous,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.gold : scheme.outline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 16, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BasmalaCard extends StatelessWidget {
  const _BasmalaCard({required this.detail});

  final SurahDetail detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
        child: Column(
          children: <Widget>[
            Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              textAlign: TextAlign.center,
              style: AppTheme.quranStyle(
                fontScale: 1,
                color: Theme.of(context).colorScheme.primary,
                baseSize: 23,
              ),
            ),
            const SizedBox(height: 8),
            const GoldDivider(width: 150),
            const SizedBox(height: 8),
            Text(
              detail.reciterName.isEmpty
                  ? 'تلاوة: ${detail.surah.englishName}'
                  : 'تلاوة: ${detail.reciterName}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AyahRow extends StatelessWidget {
  const _AyahRow({
    super.key,
    required this.ayah,
    required this.fontScale,
    required this.selected,
    required this.playing,
    required this.bookmarked,
    required this.onTap,
  });

  final Ayah ayah;
  final double fontScale;
  final bool selected;
  final bool playing;
  final bool bookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border(
                bottom: BorderSide(
                  color: AppColors.line.withValues(alpha: 0.7),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AyahMedallion(number: '${ayah.numberInSurah}'),
                    const Spacer(),
                    if (playing)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(Icons.graphic_eq_rounded,
                            size: 16, color: AppColors.green),
                      ),
                    if (bookmarked)
                      const Icon(Icons.bookmark_rounded,
                          size: 16, color: AppColors.gold),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ayah.text,
                  textAlign: TextAlign.start,
                  style: AppTheme.quranStyle(
                    fontScale: fontScale,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioPlayer extends StatelessWidget {
  const _AudioPlayer({required this.audio, required this.onToggle});

  final AudioController audio;
  final VoidCallback onToggle;

  String _fmt(Duration duration) {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Row(
        children: <Widget>[
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: audio.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.goldSoft,
                      ),
                    )
                  : Icon(
                      audio.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.goldSoft,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StreamBuilder<Duration>(
              stream: audio.positionStream,
              builder: (BuildContext context, AsyncSnapshot<Duration> snapshot) {
                return StreamBuilder<Duration?>(
                  stream: audio.durationStream,
                  builder: (BuildContext context,
                      AsyncSnapshot<Duration?> durationSnapshot) {
                    final Duration position = snapshot.data ?? Duration.zero;
                    final Duration duration =
                        durationSnapshot.data ?? Duration.zero;
                    final double max =
                        duration.inMilliseconds.toDouble().clamp(1.0, 1e9);
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 12,
                            ),
                          ),
                          child: Slider(
                            value: position.inMilliseconds
                                .toDouble()
                                .clamp(0.0, max),
                            max: max,
                            activeColor: AppColors.green,
                            inactiveColor: AppColors.greenSoft,
                            onChanged: duration == Duration.zero
                                ? null
                                : (double value) => audio.seek(
                                      Duration(milliseconds: value.round()),
                                    ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                _fmt(position),
                                style: const TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 10.5,
                                ),
                              ),
                              Text(
                                '-${_fmt(duration - position)}',
                                style: const TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          IconButton(
            onPressed: audio.toggleLoop,
            tooltip: 'تكرار',
            icon: Icon(
              Icons.repeat_one_rounded,
              size: 20,
              color: audio.isLooping
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderToolbar extends StatelessWidget {
  const _ReaderToolbar({
    required this.isBookmarked,
    required this.onMore,
    required this.onSave,
    required this.onNext,
    required this.onTafsir,
  });

  final bool isBookmarked;
  final VoidCallback onMore;
  final VoidCallback onSave;
  final VoidCallback onNext;
  final VoidCallback onTafsir;

  @override
  Widget build(BuildContext context) {
    final List<(IconData, String, VoidCallback)> items =
        <(IconData, String, VoidCallback)>[
      (Icons.more_horiz_rounded, 'المزيد', onMore),
      (
        isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        'حفظ',
        onSave,
      ),
      (Icons.arrow_back_rounded, 'الآية التالية', onNext),
      (Icons.menu_book_outlined, 'تفسير', onTafsir),
    ];
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[AppColors.greenDeep, AppColors.green],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            for (final (IconData icon, String label, VoidCallback onTap) item
                in items)
              Expanded(
                child: InkWell(
                  onTap: item.$3,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: <Widget>[
                        Icon(item.$1, size: 19, color: AppColors.goldSoft),
                        const SizedBox(height: 3),
                        Text(
                          item.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cream,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TafsirSheet extends StatefulWidget {
  const _TafsirSheet({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.api,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final QuranApiService api;

  @override
  State<_TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<_TafsirSheet> {
  late Future<String> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchTafsir(
      surahNumber: widget.surahNumber,
      ayahNumber: widget.ayahNumber,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Text(
                'تفسير ${widget.surahName} • الآية ${widget.ayahNumber}',
                style: const TextStyle(
                  fontFamily: 'ArefRuqaa',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(child: GoldDivider(width: 140)),
            const SizedBox(height: 12),
            Flexible(
              child: FutureBuilder<String>(
                future: _future,
                builder: (BuildContext context,
                    AsyncSnapshot<String> snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 26),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    final Object error = snapshot.error!;
                    return InlineError(
                      message: error is ApiFailure
                          ? error.message
                          : 'مش قادر يجيب التفسير.',
                      onRetry: () => setState(() {
                        _future = widget.api.fetchTafsir(
                          surahNumber: widget.surahNumber,
                          ayahNumber: widget.ayahNumber,
                        );
                      }),
                    );
                  }
                  return SingleChildScrollView(
                    child: Text(
                      snapshot.data ?? '',
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 15,
                        height: 1.9,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
