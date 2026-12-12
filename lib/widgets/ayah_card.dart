import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/ayah.dart';

/// كارت آية واحدة: النص + رقمها + الحفظ + تشغيل التلاوة.
class AyahCard extends StatelessWidget {
  const AyahCard({
    super.key,
    required this.ayah,
    required this.fontScale,
    required this.isBookmarked,
    required this.isPlaying,
    required this.isLoadingAudio,
    required this.onToggleBookmark,
    required this.onPlay,
    this.highlighted = false,
  });

  final Ayah ayah;
  final double fontScale;
  final bool isBookmarked;
  final bool isPlaying;
  final bool isLoadingAudio;
  final VoidCallback onToggleBookmark;
  final VoidCallback onPlay;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: highlighted
              ? scheme.secondary
              : scheme.outlineVariant.withValues(alpha: 0.7),
          width: highlighted ? 1.6 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${ayah.numberInSurah}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
                if (ayah.sajda) ...<Widget>[
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_downward_rounded,
                      size: 16, color: scheme.secondary),
                  const SizedBox(width: 2),
                  Text(
                    'سجدة',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: scheme.secondary),
                  ),
                ],
                const Spacer(),
                IconButton(
                  onPressed: onPlay,
                  tooltip: 'تلاوة الآية',
                  visualDensity: VisualDensity.compact,
                  icon: isLoadingAudio
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isPlaying
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_fill_rounded,
                          color: scheme.primary,
                        ),
                ),
                IconButton(
                  onPressed: onToggleBookmark,
                  tooltip: isBookmarked ? 'شيل من المحفوظات' : 'احفظ الآية',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isBookmarked ? scheme.secondary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              ayah.text,
              textAlign: TextAlign.start,
              style: AppTheme.quranStyle(
                fontScale: fontScale,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
