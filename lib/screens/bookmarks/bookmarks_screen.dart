import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../models/bookmark.dart';
import '../../providers/bookmarks_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/async_states.dart';
import '../../widgets/green_header.dart';

/// المحفوظات: شبكة كروت كريمية مع التاريخ النسبي.
class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Bookmark> bookmarks = ref.watch(bookmarksProvider);

    return Scaffold(
      body: Column(
        children: <Widget>[
          GreenHeader(
            title: 'المحفوظات',
            compact: true,
            leading: IconButton(
              onPressed: () => context.go(AppRoutes.home),
              tooltip: 'رجوع',
              icon: const Icon(Icons.arrow_forward_rounded, size: 22),
            ),
            trailing: const Icon(Icons.bookmark_rounded, size: 22),
          ),
          Expanded(
            child: bookmarks.isEmpty
                ? EmptyState(
                    title: 'مفيش آيات محفوظة لسه',
                    message:
                        'افتح أي سورة واضغط «حفظ» في شريط الأدوات، وهتلاقي الآية هنا.',
                    actionLabel: 'افتح السور',
                    onAction: () => context.go(AppRoutes.surahs),
                    icon: Icons.bookmark_border_rounded,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.92,
                    ),
                    itemCount: bookmarks.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Bookmark bookmark = bookmarks[index];
                      return _BookmarkCard(
                        bookmark: bookmark,
                        onOpen: () => context.push(
                          AppRoutes.surahReader(
                            bookmark.surahNumber,
                            ayahNumber: bookmark.ayahNumber,
                          ),
                        ),
                        onDelete: () => ref
                            .read(bookmarksProvider.notifier)
                            .remove(bookmark.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({
    required this.bookmark,
    required this.onOpen,
    required this.onDelete,
  });

  final Bookmark bookmark;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      bookmark.surahName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.greenDeep,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(10),
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 17,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'الآية ${bookmark.ayahNumber}',
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 11.5,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/quran_book.png',
                        width: 46,
                        height: 46,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        bookmark.text,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 12,
                          height: 1.7,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  const Icon(Icons.schedule_rounded,
                      size: 13, color: AppColors.gold),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      relativeArabicDate(bookmark.savedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
