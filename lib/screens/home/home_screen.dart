import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/bookmark.dart';
import '../../models/last_read.dart';
import '../../models/surah.dart';
import '../../providers/bookmarks_provider.dart';
import '../../providers/last_read_provider.dart';
import '../../providers/quran_providers.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/async_states.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/surah_tile.dart';

/// الرئيسية: متابعة القراءة + أرقام سريعة + اختصارات + سور مقترحة.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openSurah(BuildContext context, int surahNumber, {int? ayahNumber, Surah? surah}) {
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
    final AsyncValue<List<Surah>> surahsAsync = ref.watch(surahsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'السلام عليكم',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'نور',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.go(AppRoutes.settings),
                  tooltip: 'الإعدادات',
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ContinueCard(
              lastRead: lastRead,
              onOpen: () => _openSurah(
                context,
                lastRead?.surahNumber ?? 1,
                ayahNumber: lastRead?.ayahNumber,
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
                Expanded(
                  child: StatCard(
                    icon: Icons.format_quote_rounded,
                    value: '6236',
                    label: 'آية',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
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
                    lastRead?.surahNumber ?? 1,
                    ayahNumber: lastRead?.ayahNumber,
                  ),
                ),
                _QuickTile(
                  icon: Icons.tune_rounded,
                  label: 'الإعدادات',
                  onTap: () => context.go(AppRoutes.settings),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SectionHeader(
              title: 'سور مقترحة',
              actionLabel: 'الكل',
              onAction: () => context.go(AppRoutes.surahs),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 136,
              child: surahsAsync.when(
                loading: () => const Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.6),
                  ),
                ),
                error: (Object error, StackTrace stackTrace) => InlineError(
                  message: 'مش قادر يجيب السور.',
                  onRetry: () => ref.invalidate(surahsProvider),
                ),
                data: (List<Surah> surahs) {
                  final List<Surah> suggestions = surahs.take(8).toList();
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: suggestions.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Surah surah = suggestions[index];
                      return Padding(
                        padding: EdgeInsets.only(left: index == 0 ? 0 : 10),
                        child: _SuggestionCard(
                          surah: surah,
                          onTap: () => _openSurah(context, surah.number, surah: surah),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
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
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.lastRead, required this.onOpen});

  final LastRead? lastRead;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primary = theme.colorScheme.primary;
    final Color deep = Color.lerp(primary, Colors.black, 0.42) ?? primary;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[primary, deep],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            left: -26,
            bottom: -34,
            child: Opacity(opacity: 0.16, child: const AppLogo(size: 150)),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.auto_stories_rounded,
                        size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(
                      'أكمل القراءة',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  lastRead == null ? 'سورة الفاتحة' : lastRead!.surahName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  lastRead == null
                      ? 'ابدأ أول جلسة قراءة من هنا'
                      : 'وقفت عند الآية ${lastRead!.ayahNumber}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.white70),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: onOpen,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: AppColors.gold,
                    foregroundColor: const Color(0xFF1A1A1A),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: Text(lastRead == null ? 'ابدأ' : 'كمّل'),
                ),
              ],
            ),
          ),
        ],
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
    final ThemeData theme = Theme.of(context);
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
                  color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: 108,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                SurahNumberBadge(number: surah.number, size: 38),
                const SizedBox(height: 6),
                Flexible(
                  child: Text(
                    surah.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${surah.numberOfAyahs} آية',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
