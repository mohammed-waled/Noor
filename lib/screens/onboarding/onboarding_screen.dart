import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/audio_edition.dart';
import '../../providers/app_providers.dart';
import '../../providers/quran_providers.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/async_states.dart';

/// شاشة الإعداد الأول مرة: اختيار القارئ ووضع العرض وحجم خط المصحف.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String _selectedReciterId = 'ar.alafasy';
  ThemeMode _themeMode = ThemeMode.system;
  double _fontScale = 1.0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final SettingsState settings = ref.read(settingsProvider);
    _selectedReciterId = settings.reciterId;
    _themeMode = settings.themeMode;
    _fontScale = settings.fontScale;
  }

  Future<void> _finish() async {
    setState(() => _isSaving = true);
    final SettingsNotifier settings = ref.read(settingsProvider.notifier);
    final List<AudioEdition> editions =
        ref.read(audioEditionsProvider).valueOrNull ?? const <AudioEdition>[];
    AudioEdition? selected;
    for (final AudioEdition edition in editions) {
      if (edition.identifier == _selectedReciterId) {
        selected = edition;
        break;
      }
    }
    await settings.setThemeMode(_themeMode);
    await settings.setFontScale(_fontScale);
    await settings.setReciter(
      id: selected?.identifier ?? _selectedReciterId,
      name: selected?.name ?? 'مشاري العفاسي',
    );
    await ref.read(prefsProvider).setOnboardingDone(true);
    ref.read(appSessionProvider).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<AudioEdition>> editionsAsync =
        ref.watch(audioEditionsProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: <Widget>[
            const Center(child: AppLogo(size: 96)),
            const SizedBox(height: 18),
            Text(
              'نور',
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'قرآنك في مكان واحد: قراءة هادية، تلاوة، ومحفوظات',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            _SectionTitle(title: 'اختر القارئ'),
            const SizedBox(height: 10),
            editionsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 22),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (Object error, StackTrace stackTrace) => InlineError(
                message: 'مش قادر يجيب قائمة القرّاء.',
                onRetry: () => ref.invalidate(audioEditionsProvider),
              ),
              data: (List<AudioEdition> editions) {
                final String selectedId = editions.any(
                  (AudioEdition edition) => edition.identifier == _selectedReciterId,
                )
                    ? _selectedReciterId
                    : editions.first.identifier;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final AudioEdition edition in editions)
                      ChoiceChip(
                        label: Text(edition.name),
                        selected: edition.identifier == selectedId,
                        onSelected: (bool selected) {
                          if (!selected) {
                            return;
                          }
                          setState(() => _selectedReciterId = edition.identifier);
                        },
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 26),
            _SectionTitle(title: 'وضع العرض'),
            const SizedBox(height: 10),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text('فاتح'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text('غامق'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: Text('النظام'),
                  icon: Icon(Icons.brightness_auto_outlined),
                ),
              ],
              selected: <ThemeMode>{_themeMode},
              onSelectionChanged: (Set<ThemeMode> selection) {
                setState(() => _themeMode = selection.first);
              },
            ),
            const SizedBox(height: 26),
            _SectionTitle(title: 'حجم خط المصحف'),
            Row(
              children: <Widget>[
                Expanded(
                  child: Slider(
                    value: _fontScale,
                    min: 0.85,
                    max: 1.6,
                    divisions: 15,
                    label: '${(_fontScale * 100).round()}%',
                    onChanged: (double value) =>
                        setState(() => _fontScale = value),
                  ),
                ),
                SizedBox(
                  width: 52,
                  child: Text(
                    '${(_fontScale * 100).round()}%',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                style: AppTheme.quranStyle(
                  fontScale: _fontScale,
                  color: theme.colorScheme.onSurface,
                  baseSize: 20,
                ),
              ),
            ),
            const SizedBox(height: 30),
            FilledButton(
              onPressed: _isSaving ? null : _finish,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Text('ابدأ القراءة'),
            ),
            const SizedBox(height: 12),
            Text(
              'تقدر تغيّر كل الإعدادات بعدين من شاشة الإعدادات.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
