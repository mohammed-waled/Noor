import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';

/// شاشة البداية: صورة كاملة، ظهور ناعم، وخط تقدّم ذهبي، وبعدها الراوتر يقرّر
/// إذا كان المستخدم محتاج شاشة الإعداد الأول ولا الرئيسية على طول.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  /// أقل مدة تفضل فيها الشاشة ظاهرة، عشان الظهور يبان ناعم مش خبطة.
  static const Duration _minimumDuration = Duration(milliseconds: 1200);
  static const Duration _fadeDuration = Duration(milliseconds: 700);

  late final AnimationController _fade;
  late final AnimationController _progress;
  late final Animation<double> _fadeOpacity;
  late final Animation<double> _fadeScale;
  Timer? _exitTimer;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: _fadeDuration);
    _progress = AnimationController(vsync: this, duration: _minimumDuration);
    _fadeOpacity = CurvedAnimation(parent: _fade, curve: Curves.easeOut);
    _fadeScale = Tween<double>(begin: 1.04, end: 1.0).animate(
      CurvedAnimation(parent: _fade, curve: Curves.easeOutCubic),
    );
    _fade.forward();
    _progress.forward();
    _exitTimer = Timer(_minimumDuration, _goNext);
  }

  void _goNext() {
    if (!mounted) {
      return;
    }
    // الـguard في الراوتر هو اللي بيحوّل للإعداد الأول لو لسه مخلصش.
    context.go(AppRoutes.home);
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    _fade.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          FadeTransition(
            opacity: _fadeOpacity,
            child: ScaleTransition(
              scale: _fadeScale,
              child: Image.asset(
                'assets/images/noor_splash.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 0, 30, 24),
                child: _GoldProgress(animation: _progress),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// خط تقدّم رفيع بلون ذهبي، بيمتلئ من اليمين للشمال مع اتجاه الواجهة.
class _GoldProgress extends StatelessWidget {
  const _GoldProgress({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        return SizedBox(
          height: 2.6,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: animation.value.clamp(0.0, 1.0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.55),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
