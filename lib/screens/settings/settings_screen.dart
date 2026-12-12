import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/audio_edition.dart';
import '../../providers/app_providers.dart';
import '../../providers/quran_providers.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/async_states.dart';

/// الإعدادات: الثيم، حجم الخط، القارئ، وإعادة الإعداد الأول.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _restartOnboarding(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('إعادة الإعداد الأولي'),
          content: const Text(
            'هترجع لشاشة اختيار القارئ ووضع العرض من الأول. المحفوظات مش هتتأثر.',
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
    final ThemeData theme = Theme.of(context);
    final SettingsState settings = ref.watch(settingsProvider);
    final SettingsNotifier settingsNotifier = ref.read(settingsProvider.notifier);
    final AsyncValue<List<AudioEdition>> editionsAsync =
        ref.watch(audioEditionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          _SettingsSection(
            title: 'المظهر',
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text('فاتح'),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text('غامق'),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: Text('النظام'),
                ),
              ],
              selected: <ThemeMode>{settings.themeMode},
              onSelectionChanged: (Set<ThemeMode> selection) {
                settingsNotifier.setThemeMode(selection.first);
              },
            ),
          ),
          _SettingsSection(
            title: 'حجم خط المصحف',
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Slider(
                        value: settings.fontScale,
                        min: 0.85,
                        max: 1.6,
                        divisions: 15,
                        label: '${(settings.fontScale * 100).round()}%',
                        onChanged: (double value) =>
                            settingsNotifier.setFontScale(value),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${(settings.fontScale * 100).round()}%',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'إِنَّ مَعَ ٱلْعُسْرِ يُسْرًا',
                  textAlign: TextAlign.center,
                  style: AppTheme.quranStyle(
                    fontScale: settings.fontScale,
                    color: theme.colorScheme.onSurface,
                    baseSize: 20,
                  ),
                ),
              ],
            ),
          ),
          _SettingsSection(
            title: 'القارئ',
            child: editionsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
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
                return DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    value: hasCurrent ? settings.reciterId : null,
                    hint: Text(settings.reciterName),
                    items: <DropdownMenuItem<String>>[
                      for (final AudioEdition edition in editions)
                        DropdownMenuItem<String>(
                          value: edition.identifier,
                          child: Text(
                            edition.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                );
              },
            ),
          ),
          _SettingsSection(
            title: 'البيانات',
            child: Column(
              children: <Widget>[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.restart_alt_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('إعادة الإعداد الأولي'),
                  subtitle: const Text('تغيير القارئ ووضع العرض من الأول'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => _restartOnboarding(context, ref),
                ),
              ],
            ),
          ),
          _SettingsSection(
            title: 'عن التطبيق',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'نور • الإصدار 1.0.0',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  'بيانات السور والآيات والتلاوات من alquran.cloud، '
                  'وخط المصحف Amiri وخط الواجهة Tajawal.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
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

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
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
