import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/bookmark.dart';
import '../../models/last_read.dart';
import '../../models/prayer_times.dart';
import '../../models/surah.dart';
import '../../providers/bookmarks_provider.dart';
import '../../providers/last_read_provider.dart';
import '../../providers/quran_providers.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/green_header.dart';
import '../../widgets/ornaments.dart';

/// الرئيسية: آخر موضع، السورة التالية، وردك اليومي، ومواقيت الصلاة.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openSurah(
    BuildContext context,
    int surahNumber, {
    int? ayahNumber,
    Surah? surah,
  }) {
    context.push(
      AppRoutes.surahReader(surahNumber, ayahNumber: ayahNumber),
      extra: surah,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SettingsState settings = ref.watch(settingsProvider);
    final List<Bookmark> bookmarks = ref.watch(bookmarksProvider);
    final LastRead? lastRead = ref.watch(lastReadProvider);
    final List<Surah> surahs =
        ref.watch(surahsProvider).valueOrNull ?? const <Surah>[];
    final AsyncValue<PrayerTimes?> prayerAsync = ref.watch(prayerTimesProvider);

    Surah? findSurah(int number) {
      for (final Surah surah in surahs) {
        if (surah.number == number) {
          return surah;
        }
      }
      return null;
    }

    final int currentNumber = lastRead?.surahNumber ?? 1;
    final int currentAyah = lastRead?.ayahNumber ?? 1;
    final Surah? currentSurah = findSurah(currentNumber);
    final Surah? nextSurah = findSurah(currentNumber + 1);
    final int totalAyahs = currentSurah?.numberOfAyahs ?? 0;
    final int wirdStart = totalAyahs == 0
        ? currentAyah
        : (currentAyah >= totalAyahs ? 1 : currentAyah + 1);
    final int wirdEnd = totalAyahs == 0
        ? wirdStart + 9
        : (wirdStart + 9 > totalAyahs ? totalAyahs : wirdStart + 9);

    return Scaffold(
      body: Column(
        children: <Widget>[
          GreenHeader(
            title: 'نور',
            compact: true,
            leading: IconButton(
              onPressed: () => context.go(AppRoutes.settings),
              tooltip: 'الإعدادات',
              icon: const Icon(Icons.settings_outlined, size: 22),
            ),
            trailing: IconButton(
              onPressed: () => context.go(AppRoutes.surahs),
              tooltip: 'السور',
              icon: const Icon(Icons.menu_book_rounded, size: 22),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
              children: <Widget>[
                _LastPositionCard(
                  surahName: currentSurah?.name ?? lastRead?.surahName ?? 'سورة الفاتحة',
                  ayahNumber: currentAyah,
                  totalAyahs: totalAyahs,
                  onContinue: () => _openSurah(
                    context,
                    currentNumber,
                    ayahNumber: currentAyah,
                    surah: currentSurah,
                  ),
                ),
                const SizedBox(height: 12),
                _NextSurahCard(
                  surah: nextSurah,
                  onOpen: nextSurah == null
                      ? null
                      : () => _openSurah(
                            context,
                            nextSurah.number,
                            surah: nextSurah,
                          ),
                ),
                const SizedBox(height: 12),
                _DailyWirdCard(
                  surahName: currentSurah?.name ?? 'سورة الفاتحة',
                  start: wirdStart,
                  end: wirdEnd,
                  onOpen: () => _openSurah(
                    context,
                    currentNumber,
                    ayahNumber: wirdStart,
                    surah: currentSurah,
                  ),
                ),
                const SizedBox(height: 12),
                prayerAsync.when(
                  loading: () => const _PrayerTimesShell(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        ),
                      ),
                    ),
                  ),
                  error: (Object error, StackTrace stackTrace) =>
                      const SizedBox.shrink(),
                  data: (PrayerTimes? times) {
                    if (times == null) {
                      return const SizedBox.shrink();
                    }
                    return _PrayerTimesCard(times: times);
                  },
                ),
                const SizedBox(height: 14),
                _SummaryRow(
                  bookmarks: bookmarks.length,
                  reciter: settings.reciterName,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}

class _LastPositionCard extends StatelessWidget {
  const _LastPositionCard({
    required this.surahName,
    required this.ayahNumber,
    required this.totalAyahs,
    required this.onContinue,
  });

  final String surahName;
  final int ayahNumber;
  final int totalAyahs;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ArabesqueFrame(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.auto_stories_rounded,
                  size: 16, color: AppColors.gold),
              const SizedBox(width: 6),
              Text(
                'آخر موضع قراءة',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      surahName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'ArefRuqaa',
                        fontSize: 24,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.greenDeep,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الآية $ayahNumber',
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/quran_book.png',
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          if (totalAyahs > 0) ...<Widget>[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (ayahNumber / totalAyahs).clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: AppColors.greenSoft,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.greenDeep),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: FilledButton.icon(
              onPressed: onContinue,
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: const Text('متابعة القراءة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextSurahCard extends StatelessWidget {
  const _NextSurahCard({required this.surah, required this.onOpen});

  final Surah? surah;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'السورة التالية',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      surah?.name ?? 'خلصت المصحف',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'ArefRuqaa',
                        fontSize: 20,
                        height: 1.6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.greenDeep,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      surah == null ? 'ابدأ من الأول تاني' : '(${surah!.numberOfAyahs} آية)',
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/mosque_bg.png',
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyWirdCard extends StatelessWidget {
  const _DailyWirdCard({
    required this.surahName,
    required this.start,
    required this.end,
    required this.onOpen,
  });

  final String surahName;
  final int start;
  final int end;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check_rounded,
                    size: 20, color: AppColors.greenDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'وردك اليومي',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'من $surahName، الآية $start - $end',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: AppColors.inkSoft),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerTimesShell extends StatelessWidget {
  const _PrayerTimesShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.mosque_rounded,
                    size: 17, color: AppColors.gold),
                const SizedBox(width: 6),
                const Text(
                  'مواقيت الصلاة',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _PrayerTimesCard extends StatelessWidget {
  const _PrayerTimesCard({required this.times});

  final PrayerTimes times;

  bool _isNext(PrayerTime item, DateTime now) {
    final List<String> parts = item.time.split(':');
    if (parts.length != 2) {
      return false;
    }
    final int hour = int.tryParse(parts[0]) ?? 0;
    final int minute = int.tryParse(parts[1]) ?? 0;
    return hour > now.hour || (hour == now.hour && minute >= now.minute);
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    PrayerTime? next;
    for (final PrayerTime item in times.times) {
      if (_isNext(item, now)) {
        next = item;
        break;
      }
    }
    return _PrayerTimesShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 2),
          Text(
            times.city,
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 11.5,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final PrayerTime item in times.times)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Icon(
                        item.icon == 0
                            ? Icons.nightlight_round
                            : item.icon == 2
                                ? Icons.dark_mode_rounded
                                : Icons.wb_sunny_rounded,
                        size: 16,
                        color: next?.name == item.name
                            ? AppColors.gold
                            : AppColors.inkSoft,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 10.5,
                          fontWeight: next?.name == item.name
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: next?.name == item.name
                              ? AppColors.greenDeep
                              : AppColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.time,
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: next?.name == item.name
                              ? AppColors.greenDeep
                              : AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.bookmarks, required this.reciter});

  final int bookmarks;
  final String reciter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Icon(Icons.bookmark_rounded, size: 15, color: AppColors.gold),
        const SizedBox(width: 5),
        Text(
          '$bookmarks محفوظة',
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 12,
            color: AppColors.inkSoft,
          ),
        ),
        const SizedBox(width: 14),
        const Icon(Icons.record_voice_over_rounded,
            size: 15, color: AppColors.gold),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            reciter,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 12,
              color: AppColors.inkSoft,
            ),
          ),
        ),
      ],
    );
  }
}
