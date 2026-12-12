import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// هيدر أخضر موحّد: عنوان بخط عربي زخرفي وأيقونات على الجنبين.
class GreenHeader extends StatelessWidget {
  const GreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.compact = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[AppColors.greenDeep, AppColors.green],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            compact ? 8 : 14,
            12,
            compact ? 10 : 18,
          ),
          child: Row(
            children: <Widget>[
              SizedBox(width: 44, child: leading),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'ArefRuqaa',
                        fontSize: compact ? 22 : 30,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cream,
                        height: 1.5,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 12.5,
                          color: AppColors.greenSoft,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 44, child: trailing),
            ],
          ),
        ),
      ),
    );
  }
}
