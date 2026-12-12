import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_routes.dart';
import '../../models/api_failure.dart';
import '../../models/surah.dart';
import '../../providers/quran_providers.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/async_states.dart';
import '../../widgets/surah_tile.dart';

/// قائمة السور: فورم بحث متحقق منه + ListView.builder.
class SurahsScreen extends ConsumerStatefulWidget {
  const SurahsScreen({super.key});

  @override
  ConsumerState<SurahsScreen> createState() => _SurahsScreenState();
}

class _SurahsScreenState extends ConsumerState<SurahsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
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
    final String query = _query.trim();
    if (query.isEmpty) {
      return;
    }
    final int? number = int.tryParse(_toWesternDigits(query));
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('السور'),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.go(AppRoutes.bookmarks),
            tooltip: 'المحفوظات',
            icon: const Icon(Icons.bookmark_border_rounded),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: TextFormField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                validator: _validateQuery,
                onChanged: (String value) => setState(() => _query = value),
                onFieldSubmitted: (String value) {
                  final List<Surah>? surahs = surahsAsync.valueOrNull;
                  if (surahs != null) {
                    _submit(surahs);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'ابحث باسم السورة أو رقمها',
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
              loading: () => const LoadingView(message: 'بيتم تحميل السور...'),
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
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Surah surah = filtered[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SurahTile(
                        surah: surah,
                        onTap: () => _openSurah(surah),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}
