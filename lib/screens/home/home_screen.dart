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
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

/// الرئيسية: آخر موضع، إحصائيات، تصفح، ومواقيت الصلاة والسورة التالية والورد.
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
    final ThemeData theme = Theme.of(context);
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
              onPressed: () => context.go(AppRoutes.surahs),
              tooltip: 'السور',
              icon: const Icon(Icons.menu_book_rounded, size: 22),
            ),
            trailing: IconButton(
              onPressed: () => context.go(AppRoutes.settings),
              tooltip: 'الإعدادات',
              icon: const Icon(Icons.settings_outlined, size: 22),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
              children: <Widget>[
                _LastPositionCard(
                  surahName:
                      currentSurah?.name ?? lastRead?.surahName ?? 'سورة الفاتحة',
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
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: StatCard(
                        icon: Icons.menu_book_rounded,
                        value: '114',
                        label: 'سورة',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        icon: Icons.bookmark_rounded,
                        value: '${bookmarks.length}',
                        label: 'محفوظة',
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: StatCard(
                        icon: Icons.format_quote_rounded,
                        value: '6236',
                        label: 'آية',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'تصفح'),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.95,
                  children: <Widget>[
                    _QuickTile(
                      icon: Icons.menu_book_rounded,
                      label: 'كل السور',
                      onTap: () => context.go(AppRoutes.surahs),
                    ),
                    _QuickTile(
                      icon: Icons.bookmark_rounded,
                      label: 'المحفوظات',
                      onTap: () => context.go(AppRoutes.bookmarks),
                    ),
                    _QuickTile(
                      icon: Icons.play_circle_outline_rounded,
                      label: 'متابعة القراءة',
                      onTap: () => _openSurah(
                        context,
                        currentNumber,
                        ayahNumber: currentAyah,
                        surah: currentSurah,
                      ),
                    ),
                    _QuickTile(
                      icon: Icons.search_rounded,
                      label: 'بحث في الآيات',
                      onTap: () => context.push(AppRoutes.search),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                prayerAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (Object error, StackTrace stackTrace) =>
                      const SizedBox.shrink(),
                  data: (PrayerTimes? times) => times == null
                      ? const SizedBox.shrink()
                      : _PrayerTimesCard(times: times),
                ),
                const SizedBox(height: 10),
                _FlatRow(
                  title: 'السورة التالية',
                  value: nextSurah == null
                      ? 'خلصت المصحف'
                      : '${nextSurah.name} (${nextSurah.numberOfAyahs} آية)',
                  icon: Icons.skip_next_rounded,
                  onTap: nextSurah == null
                      ? null
                      : () => _openSurah(
                            context,
                            nextSurah.number,
                            surah: nextSurah,
                          ),
                ),
                const SizedBox(height: 10),
                _FlatRow(
                  title: 'وردك اليومي',
                  value: 'من $currentSurah'.isEmpty
                      ? ''
                      : 'من ${currentSurah?.name ?? 'سورة الفاتحة'}، الآية $wirdStart - $wirdEnd',
                  icon: Icons.check_circle_outline_rounded,
                  onTap: () => _openSurah(
                    context,
                    currentNumber,
                    ayahNumber: wirdStart,
                    surah: currentSurah,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'القارئ الحالي: ${settings.reciterName}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
            const SizedBox(height: 10),
            Text(
              surahName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'ArefRuqaa',
                fontSize: 26,
                height: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'الآية $ayahNumber${totalAyahs > 0 ? ' من $totalAyahs' : ''}',
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 13,
              ),
            ),
            if (totalAyahs > 0) ...<Widget>[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (ayahNumber / totalAyahs).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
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
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.mosque_rounded, size: 17, color: AppColors.gold),
                const SizedBox(width: 6),
                const Text(
                  'مواقيت الصلاة',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  times.city,
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                              : Theme.of(context).colorScheme.onSurfaceVariant,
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
                                : Theme.of(context).colorScheme.onSurfaceVariant,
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
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatRow extends StatelessWidget {
  const _FlatRow({
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                child: Icon(icon, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
