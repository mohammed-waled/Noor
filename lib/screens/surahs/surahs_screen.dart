import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/api_failure.dart';
import '../../models/surah.dart';
import '../../providers/last_read_provider.dart';
import '../../providers/quran_providers.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/async_states.dart';
import '../../widgets/green_header.dart';
import '../../widgets/ornaments.dart';

/// قائمة السور: بحث متحقق منه + صفوف بوردات هندسية.
class SurahsScreen extends ConsumerStatefulWidget {
  const SurahsScreen({super.key});

  @override
  ConsumerState<SurahsScreen> createState() => _SurahsScreenState();
}

class _SurahsScreenState extends ConsumerState<SurahsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  String _toWesternDigits(String input) {
    const String arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    final StringBuffer buffer = StringBuffer();
    for (final String character in input.split('')) {
      final int index = arabicDigits.indexOf(character);
      buffer.write(index >= 0 ? '$index' : character);
    }
    return buffer.toString();
  }

  String? _validateQuery(String? value) {
    final String query = (value ?? '').trim();
    if (query.isEmpty) {
      return null;
    }
    final int? number = int.tryParse(_toWesternDigits(query));
    if (number != null) {
      if (number < 1 || number > 114) {
        return 'رقم السورة لازم يكون بين 1 و114';
      }
      return null;
    }
    if (query.length < 2) {
      return 'اكتب حرفين على الأقل للبحث بالاسم';
    }
    return null;
  }

  List<Surah> _filter(List<Surah> surahs) {
    final String query = _query.trim();
    if (query.isEmpty) {
      return surahs;
    }
    final int? number = int.tryParse(_toWesternDigits(query));
    if (number != null) {
      return surahs
          .where((Surah surah) => surah.number == number)
          .toList(growable: false);
    }
    final String normalized = query.toLowerCase();
    return surahs
        .where(
          (Surah surah) =>
              surah.name.contains(query) ||
              surah.englishName.toLowerCase().contains(normalized) ||
              surah.englishNameTranslation.toLowerCase().contains(normalized),
        )
        .toList(growable: false);
  }

  void _openSurah(Surah surah) {
    context.push(AppRoutes.surahReader(surah.number), extra: surah);
  }

  void _submit(List<Surah> surahs) {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final int? number = int.tryParse(_toWesternDigits(_query.trim()));
    if (number == null) {
      return;
    }
    for (final Surah surah in surahs) {
      if (surah.number == number) {
        _openSurah(surah);
        return;
      }
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _formKey.currentState?.reset();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Surah>> surahsAsync = ref.watch(surahsProvider);
    final int? lastSurah = ref.watch(lastReadProvider)?.surahNumber;

    return Scaffold(
      body: Column(
        children: <Widget>[
          GreenHeader(
            title: 'سور القرآن الكريم',
            compact: true,
            leading: IconButton(
              onPressed: () => context.go(AppRoutes.home),
              tooltip: 'رجوع',
              icon: const Icon(Icons.arrow_forward_rounded, size: 22),
            ),
            trailing: IconButton(
              onPressed: () => context.push(AppRoutes.search),
              tooltip: 'بحث في الآيات',
              icon: const Icon(Icons.search_rounded, size: 22),
            ),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: TextFormField(
                      controller: _searchController,
                      focusNode: _searchFocus,
                      textInputAction: TextInputAction.search,
                      validator: _validateQuery,
                      onChanged: (String value) =>
                          setState(() => _query = value),
                      onFieldSubmitted: (String value) {
                        final List<Surah>? surahs = surahsAsync.valueOrNull;
                        if (surahs != null) {
                          _submit(surahs);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'ابحث عن سورة...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                onPressed: _clearSearch,
                                tooltip: 'مسح البحث',
                                icon: const Icon(Icons.close_rounded, size: 20),
                              ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: surahsAsync.when(
                    loading: () =>
                        const LoadingView(message: 'بيتم تحميل السور...'),
                    error: (Object error, StackTrace stackTrace) => ErrorView(
                      message: error is ApiFailure
                          ? error.message
                          : 'مش قادر يحمّل قائمة السور.',
                      onRetry: () => ref.invalidate(surahsProvider),
                    ),
                    data: (List<Surah> surahs) {
                      final List<Surah> filtered = _filter(surahs);
                      if (filtered.isEmpty) {
                        return EmptyState(
                          title: 'مفيش نتايج',
                          message:
                              'مفيش سورة مطابقة لـ«$_query». جرّب اسم تاني أو رقم من 1 لـ114.',
                          actionLabel: 'مسح البحث',
                          onAction: _clearSearch,
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                        itemCount: filtered.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final Surah surah = filtered[index];
                          return _SurahRow(
                            surah: surah,
                            highlighted: surah.number == lastSurah,
                            onTap: () => _openSurah(surah),
                          );
                        },
                      );
                    },
                  ),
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

class _SurahRow extends StatelessWidget {
  const _SurahRow({
    required this.surah,
    required this.highlighted,
    required this.onTap,
  });

  final Surah surah;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: highlighted
          ? scheme.primary.withValues(alpha: 0.16)
          : scheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: highlighted ? scheme.primary : scheme.outline,
              width: highlighted ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: highlighted ? scheme.primary : scheme.surface,
                  border: Border.all(color: AppColors.gold),
                ),
                child: Text(
                  '${surah.number}',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: highlighted
                        ? scheme.onPrimary
                        : scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      surah.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.numberOfAyahs} آية • ${surah.revelationLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Rosette(size: 30, color: AppColors.gold.withValues(alpha: 0.75)),
            ],
          ),
        ),
      ),
    );
  }
}
