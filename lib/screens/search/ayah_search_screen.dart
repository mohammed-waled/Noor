import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/api_failure.dart';
import '../../models/ayah_search_result.dart';
import '../../providers/quran_providers.dart';
import '../../widgets/async_states.dart';
import '../../widgets/green_header.dart';
import '../../widgets/ornaments.dart';

/// بحث في نص المصحف: يكتب كلمة أو جزء آية، ويطلعله الآيات ويقدر يروحلها.
class AyahSearchScreen extends ConsumerStatefulWidget {
  const AyahSearchScreen({super.key});

  @override
  ConsumerState<AyahSearchScreen> createState() => _AyahSearchScreenState();
}

class _AyahSearchScreenState extends ConsumerState<AyahSearchScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  String _submitted = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final String query = (value ?? '').trim();
    if (query.isEmpty) {
      return 'اكتب كلمة أو جزء من آية للبحث';
    }
    if (query.length < 2) {
      return 'اكتب حرفين على الأقل';
    }
    return null;
  }

  void _search() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _submitted = _controller.text.trim());
  }

  void _openResult(AyahSearchResult result) {
    context.push(
      AppRoutes.surahReader(result.surahNumber, ayahNumber: result.ayahNumber),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<AyahSearchResult>>? results =
        _submitted.isEmpty ? null : ref.watch(ayahSearchProvider(_submitted));

    return Scaffold(
      body: Column(
        children: <Widget>[
          GreenHeader(
            title: 'بحث في الآيات',
            compact: true,
            leading: IconButton(
              onPressed: () => context.pop(),
              tooltip: 'رجوع',
              icon: const Icon(Icons.arrow_forward_rounded, size: 22),
            ),
            trailing: const Icon(Icons.search_rounded, size: 22),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: TextFormField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                validator: _validate,
                onFieldSubmitted: (String value) => _search(),
                decoration: InputDecoration(
                  hintText: 'اكتب كلمة أو جزء من آية',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    onPressed: _search,
                    tooltip: 'ابحث',
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: results == null
                ? const EmptyState(
                    title: 'ابحث في المصحف كله',
                    message:
                        'اكتب كلمة أو جزء من آية، وهنجيبلك كل الآيات اللي فيها '
                        'وتقدر تروح لأي واحدة منها في سورتها.',
                    icon: Icons.search_rounded,
                  )
                : results.when(
                    loading: () => const LoadingView(message: 'بيتم البحث...'),
                    error: (Object error, StackTrace stackTrace) => ErrorView(
                      message: error is ApiFailure
                          ? error.message
                          : 'البحث مش شغال دلوقتي.',
                      onRetry: () =>
                          ref.invalidate(ayahSearchProvider(_submitted)),
                    ),
                    data: (List<AyahSearchResult> matches) {
                      if (matches.isEmpty) {
                        return EmptyState(
                          title: 'مفيش نتايج',
                          message: 'مفيش آية فيها «$_submitted». جرّب كلمة تانية.',
                          icon: Icons.search_off_rounded,
                        );
                      }
                      return Column(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 2, 18, 6),
                            child: Row(
                              children: <Widget>[
                                const Icon(Icons.filter_list_rounded,
                                    size: 15, color: AppColors.gold),
                                const SizedBox(width: 5),
                                Text(
                                  '${matches.length} نتيجة',
                                  style: TextStyle(
                                    fontFamily: 'Tajawal',
                                    fontSize: 12,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                              itemCount: matches.length,
                              itemBuilder: (BuildContext context, int index) {
                                final AyahSearchResult result = matches[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Card(
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () => _openResult(result),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            12, 10, 12, 12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: <Widget>[
                                            Row(
                                              children: <Widget>[
                                                AyahMedallion(
                                                  number: '${result.ayahNumber}',
                                                  size: 32,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    result.surahName,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'Tajawal',
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurface,
                                                    ),
                                                  ),
                                                ),
                                                Icon(
                                                  Icons.chevron_left_rounded,
                                                  size: 18,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              result.text,
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                height: 1.9,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
