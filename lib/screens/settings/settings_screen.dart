import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/audio_edition.dart';
import '../../providers/app_providers.dart';
import '../../providers/quran_providers.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/async_states.dart';
import '../../widgets/green_header.dart';
import '../../widgets/ornaments.dart';

/// الإعدادات: المظهر، حجم الخط، القارئ، مدينة المواقيت، وعن التطبيق.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const List<(String, String)> _cities = <(String, String)>[
    ('كفر الشيخ', 'Egypt'),
    ('القاهرة', 'Egypt'),
    ('الإسكندرية', 'Egypt'),
    ('المنصورة', 'Egypt'),
    ('أسيوط', 'Egypt'),
    ('مكة المكرمة', 'Saudi Arabia'),
    ('المدينة المنورة', 'Saudi Arabia'),
    ('الرياض', 'Saudi Arabia'),
    ('دبي', 'United Arab Emirates'),
    ('عمّان', 'Jordan'),
  ];

  Future<void> _restartOnboarding(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('إعادة الإعداد الأولي'),
          content: const Text(
            'هترجع لشاشة اختيار القارئ والثيم من الأول. المحفوظات مش هتتأثر.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('إعادة'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(prefsProvider).setOnboardingDone(false);
    ref.read(appSessionProvider).restartOnboarding();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SettingsState settings = ref.watch(settingsProvider);
    final SettingsNotifier settingsNotifier =
        ref.read(settingsProvider.notifier);
    final AsyncValue<List<AudioEdition>> editionsAsync =
        ref.watch(audioEditionsProvider);

    return Scaffold(
      body: Column(
        children: <Widget>[
          GreenHeader(
            title: 'الإعدادات',
            compact: true,
            leading: IconButton(
              onPressed: () => context.go(AppRoutes.home),
              tooltip: 'رجوع',
              icon: const Icon(Icons.arrow_forward_rounded, size: 22),
            ),
            trailing: const Icon(Icons.settings_rounded, size: 22),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
              children: <Widget>[
                _SettingsCard(
                  title: 'المظهر',
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _ThemeOption(
                          label: 'داكن',
                          icon: Icons.nightlight_round,
                          selected: settings.themeMode == ThemeMode.dark,
                          onTap: () =>
                              settingsNotifier.setThemeMode(ThemeMode.dark),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ThemeOption(
                          label: 'فاتح',
                          icon: Icons.wb_sunny_rounded,
                          selected: settings.themeMode == ThemeMode.light,
                          onTap: () =>
                              settingsNotifier.setThemeMode(ThemeMode.light),
                        ),
                      ),
                    ],
                  ),
                ),
                _SettingsCard(
                  title: 'حجم الخط',
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Text(
                            'Aa',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 13,
                              color: AppColors.inkSoft,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: settings.fontScale,
                              min: 0.85,
                              max: 1.6,
                              divisions: 15,
                              activeColor: AppColors.green,
                              inactiveColor: AppColors.greenSoft,
                              onChanged: (double value) =>
                                  settingsNotifier.setFontScale(value),
                            ),
                          ),
                          const Text(
                            'Aa',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.greenDeep,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'إِنَّ مَعَ ٱلْعُسْرِ يُسْرًا',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 19 * settings.fontScale,
                          height: 1.9,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                _SettingsCard(
                  title: 'القارئ',
                  child: editionsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        ),
                      ),
                    ),
                    error: (Object error, StackTrace stackTrace) => InlineError(
                      message: 'مش قادر يجيب قائمة القرّاء.',
                      onRetry: () => ref.invalidate(audioEditionsProvider),
                    ),
                    data: (List<AudioEdition> editions) {
                      final bool hasCurrent = editions.any(
                        (AudioEdition edition) =>
                            edition.identifier == settings.reciterId,
                      );
                      return Row(
                        children: <Widget>[
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.greenSoft,
                            child: Icon(
                              Icons.record_voice_over_rounded,
                              size: 18,
                              color: AppColors.greenDeep,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                borderRadius: BorderRadius.circular(16),
                                value:
                                    hasCurrent ? settings.reciterId : null,
                                hint: Text(settings.reciterName),
                                items: <DropdownMenuItem<String>>[
                                  for (final AudioEdition edition in editions)
                                    DropdownMenuItem<String>(
                                      value: edition.identifier,
                                      child: Text(
                                        edition.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontSize: 14,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                ],
                                onChanged: (String? value) {
                                  if (value == null) {
                                    return;
                                  }
                                  for (final AudioEdition edition in editions) {
                                    if (edition.identifier == value) {
                                      settingsNotifier.setReciter(
                                        id: edition.identifier,
                                        name: edition.name,
                                      );
                                      return;
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                _SettingsCard(
                  title: 'مدينة مواقيت الصلاة',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.location_on_outlined,
                          size: 18, color: AppColors.gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(16),
                            value: settings.city,
                            items: <DropdownMenuItem<String>>[
                              for (final (String city, String country) item
                                  in _cities)
                                DropdownMenuItem<String>(
                                  value: item.$1,
                                  child: Text(
                                    item.$1,
                                    style: const TextStyle(
                                      fontFamily: 'Tajawal',
                                      fontSize: 14,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              if (!_cities
                                  .any((item) => item.$1 == settings.city))
                                DropdownMenuItem<String>(
                                  value: settings.city,
                                  child: Text(settings.city),
                                ),
                            ],
                            onChanged: (String? value) {
                              if (value == null) {
                                return;
                              }
                              String country = 'Egypt';
                              for (final (String city, String countryName) item
                                  in _cities) {
                                if (item.$1 == value) {
                                  country = item.$2;
                                }
                              }
                              settingsNotifier.setCity(
                                city: value,
                                country: country,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Card(
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        leading: const Icon(Icons.info_outline_rounded),
                        title: const Text('حول التطبيق'),
                        subtitle: const Text('نور • الإصدار 1.0.0'),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'نور',
                          applicationVersion: '1.0.0',
                          children: const <Widget>[
                            Text(
                              'تطبيق لقراءة القرآن الكريم: بيانات السور والآيات '
                              'والتلاوات من alquran.cloud، ومواقيت الصلاة من '
                              'Aladhan، وخط Amiri للمصحف وTajawal للواجهة.',
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.star_outline_rounded),
                        title: const Text('تقييم التطبيق'),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('التقييم هيتاح لما التطبيق ينزل المتجر.'),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.apps_rounded),
                        title: const Text('المزيد من التطبيقات'),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('مفيش تطبيقات تانية لسه.'),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.restart_alt_rounded),
                        title: const Text('إعادة الإعداد الأولي'),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => _restartOnboarding(context, ref),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Center(child: GoldDivider(width: 160)),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'نور • مصحفك بين يديك',
                    style: TextStyle(
                      fontFamily: 'ArefRuqaa',
                      fontSize: 15,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? AppColors.greenDeep : AppColors.cream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.line,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: <Widget>[
            Icon(
              icon,
              size: 24,
              color: selected ? AppColors.goldSoft : AppColors.inkSoft,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.cream : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
