import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_routes.dart';
import '../core/theme/app_colors.dart';

/// شريط التنقل السفلي: السور، الرئيسية، المحفوظات، الإعدادات.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const List<String> _routes = <String>[
    AppRoutes.surahs,
    AppRoutes.home,
    AppRoutes.bookmarks,
    AppRoutes.settings,
  ];

  static const List<IconData> _icons = <IconData>[
    Icons.menu_book_rounded,
    Icons.home_rounded,
    Icons.bookmark_rounded,
    Icons.settings_rounded,
  ];

  static const List<String> _labels = <String>[
    'السور',
    'الرئيسية',
    'المحفوظات',
    'الإعدادات',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < _routes.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      if (i == currentIndex) {
                        return;
                      }
                      context.go(_routes[i]);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: i == currentIndex
                                ? AppColors.gold.withValues(alpha: 0.22)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _icons[i],
                            size: 22,
                            color: i == currentIndex
                                ? AppColors.gold
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _labels[i],
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: i == currentIndex
                                ? AppColors.gold
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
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
