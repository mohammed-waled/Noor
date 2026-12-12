import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/audio_edition.dart';
import '../../providers/app_providers.dart';
import '../../providers/quran_providers.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/async_states.dart';
import '../../widgets/ornaments.dart';

/// شاشة الإعداد الأول مرة: القارئ، الثيم، وحجم خط المصحف على خلفية المسجد.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String _reciterId = 'ar.alafasy';
  ThemeMode _themeMode = ThemeMode.light;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final SettingsState settings = ref.read(settingsProvider);
    _reciterId = settings.reciterId;
    _themeMode = settings.themeMode == ThemeMode.system
        ? ThemeMode.light
        : settings.themeMode;
  }

  Future<void> _finish() async {
    setState(() => _isSaving = true);
    final SettingsNotifier settings = ref.read(settingsProvider.notifier);
    final List<AudioEdition> editions =
        ref.read(audioEditionsProvider).valueOrNull ?? const <AudioEdition>[];
    AudioEdition? selected;
    for (final AudioEdition edition in editions) {
      if (edition.identifier == _reciterId) {
        selected = edition;
        break;
      }
    }
    await settings.setThemeMode(_themeMode);
    await settings.setReciter(
      id: selected?.identifier ?? _reciterId,
      name: selected?.name ?? 'مشاري العفاسي',
    );
    await ref.read(prefsProvider).setOnboardingDone(true);
    ref.read(appSessionProvider).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<AudioEdition>> editionsAsync =
        ref.watch(audioEditionsProvider);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              'assets/images/mosque_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: const Alignment(0, -0.15),
                  colors: <Color>[
                    AppColors.greenDeep.withValues(alpha: 0.88),
                    AppColors.greenDeep.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: <Widget>[
                const SizedBox(height: 28),
                Center(
                  child: Image.asset(
                    'assets/images/quran_book.png',
                    width: 136,
                    height: 136,
                  ),
                ),
                const SizedBox(height: 4),
                const Center(
                  child: Text(
                    'نور',
                    style: TextStyle(
                      fontFamily: 'ArefRuqaa',
                      fontSize: 54,
                      height: 1.6,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cream,
                    ),
                  ),
                ),
                const Center(
                  child: Text(
                    'مصحفك بين يديك',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 15,
                      color: AppColors.greenSoft,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(child: GoldDivider(width: 190)),
                const SizedBox(height: 26),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
                  decoration: BoxDecoration(
                    color: AppColors.creamCard,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.greenDeep.withValues(alpha: 0.22),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: AppColors.ink),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Text(
                        'اقرأ .. احفظ .. وارتقِ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'ArefRuqaa',
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: AppColors.greenDeep,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Center(child: GoldDivider(width: 130)),
                      const SizedBox(height: 18),
                      const _Label(
                        text: 'اختر القارئ المفضل لديك',
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 8),
                      editionsAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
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
                            (AudioEdition edition) => edition.identifier == _reciterId,
                          );
                          final String value =
                              hasCurrent ? _reciterId : editions.first.identifier;
                          return _ReciterField(
                            editions: editions,
                            value: value,
                            onChanged: (String id) =>
                                setState(() => _reciterId = id),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      const _Label(
                        text: 'اختر الثيم',
                        icon: Icons.palette_outlined,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _ThemeCard(
                              label: 'داكن',
                              icon: Icons.nightlight_round,
                              selected: _themeMode == ThemeMode.dark,
                              onTap: () => setState(
                                () => _themeMode = ThemeMode.dark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ThemeCard(
                              label: 'فاتح',
                              icon: Icons.wb_sunny_rounded,
                              selected: _themeMode == ThemeMode.light,
                              onTap: () => setState(
                                () => _themeMode = ThemeMode.light,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _isSaving ? null : _finish,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.greenDeep,
                            foregroundColor: AppColors.goldSoft,
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: AppColors.goldSoft,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text('بدء رحلتك'),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_back_rounded, size: 20),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17, color: AppColors.green),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.greenDeep,
          ),
        ),
      ],
    );
  }
}

class _ReciterField extends StatelessWidget {
  const _ReciterField({
    required this.editions,
    required this.value,
    required this.onChanged,
  });

  final List<AudioEdition> editions;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: <Widget>[
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.greenSoft,
            child: Icon(Icons.record_voice_over_rounded,
                size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: value,
                borderRadius: BorderRadius.circular(16),
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.greenDeep,
                ),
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
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.greenDeep,
                        ),
                      ),
                    ),
                ],
                onChanged: (String? next) {
                  if (next != null) {
                    onChanged(next);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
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
        padding: const EdgeInsets.symmetric(vertical: 14),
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
              size: 22,
              color: selected ? AppColors.goldSoft : AppColors.inkSoft,
            ),
            const SizedBox(height: 6),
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
