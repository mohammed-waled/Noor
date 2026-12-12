import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// وردة هندسية إسلامية (rosette) مرسومة بـCustomPainter.
class Rosette extends StatelessWidget {
  const Rosette({
    super.key,
    this.size = 34,
    this.color = AppColors.gold,
    this.petals = 12,
  });

  final double size;
  final Color color;
  final int petals;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RosettePainter(color: color, petals: petals),
      ),
    );
  }
}

class _RosettePainter extends CustomPainter {
  const _RosettePainter({required this.color, required this.petals});

  final Color color;
  final int petals;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, size.width * 0.045)
      ..color = color.withValues(alpha: 0.9);
    final Paint fill = Paint()..color = color.withValues(alpha: 0.10);

    canvas.drawCircle(center, radius * 0.95, stroke);
    canvas.drawCircle(center, radius * 0.34, fill);
    canvas.drawCircle(center, radius * 0.34, stroke);

    for (int i = 0; i < petals; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate((2 * math.pi / petals) * i);
      final Path petal = Path()
        ..moveTo(0, -radius * 0.30)
        ..quadraticBezierTo(radius * 0.20, -radius * 0.62, 0, -radius * 0.90)
        ..quadraticBezierTo(-radius * 0.20, -radius * 0.62, 0, -radius * 0.30)
        ..close();
      canvas.drawPath(petal, fill);
      canvas.drawPath(petal, stroke);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RosettePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.petals != petals;
}

/// إطار أرابيسك ذهبي بأركان مزخرفة، بيتلف حوالين أي محتوى.
class ArabesqueFrame extends StatelessWidget {
  const ArabesqueFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 22,
    this.color = AppColors.gold,
    this.filled = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ArabesquePainter(color: color, radius: radius),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: filled ? scheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

class _ArabesquePainter extends CustomPainter {
  const _ArabesquePainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = color.withValues(alpha: 0.85);
    final Paint soft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.45);

    final RRect outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.8, 0.8, size.width - 1.6, size.height - 1.6),
      Radius.circular(radius),
    );
    canvas.drawRRect(outer, stroke);
    final RRect inner = RRect.fromRectAndRadius(
      Rect.fromLTWH(6, 6, size.width - 12, size.height - 12),
      Radius.circular(math.max(6, radius - 6)),
    );
    canvas.drawRRect(inner, soft);

    // أركان مزخرفة: أربع لفات صغيرة
    final double s = math.min(size.width, size.height) * 0.16;
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(
        i.isEven ? 6 : size.width - 6,
        i < 2 ? 6 : size.height - 6,
      );
      canvas.rotate(i * math.pi / 2);
      final Path corner = Path()
        ..moveTo(0, s)
        ..quadraticBezierTo(0, 0, s, 0)
        ..moveTo(s * 0.35, s * 0.75)
        ..quadraticBezierTo(s * 0.35, s * 0.35, s * 0.75, s * 0.35);
      canvas.drawPath(corner, stroke);
      canvas.drawCircle(Offset(s * 0.16, s * 0.16), 1.8, Paint()..color = color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ArabesquePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// مدالية رقم الآية.
class AyahMedallion extends StatelessWidget {
  const AyahMedallion({
    super.key,
    required this.number,
    this.size = 40,
    this.color = AppColors.gold,
  });

  final String number;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MedallionPainter(color: color),
        child: Center(
          child: Text(
            number,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: size * 0.36,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _MedallionPainter extends CustomPainter {
  const _MedallionPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color;
    final Paint fill = Paint()..color = color.withValues(alpha: 0.10);

    canvas.drawCircle(center, radius - 1, fill);
    canvas.drawCircle(center, radius - 1, stroke);

    final Path star = Path();
    const int points = 8;
    for (int i = 0; i < points * 2; i++) {
      final double r = i.isEven ? radius * 0.86 : radius * 0.62;
      final double angle = (math.pi / points) * i - math.pi / 2;
      final Offset p =
          center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = color.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_MedallionPainter oldDelegate) => oldDelegate.color != color;
}

/// فاصل ذهبي بمعين في النص.
class GoldDivider extends StatelessWidget {
  const GoldDivider({super.key, this.width = 160});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 12,
      child: CustomPaint(painter: _DividerPainter()),
    );
  }
}

class _DividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..strokeWidth = 1.2
      ..color = AppColors.gold.withValues(alpha: 0.85);
    final double y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width / 2 - 12, y), line);
    canvas.drawLine(Offset(size.width / 2 + 12, y), Offset(size.width, y), line);
    final Path diamond = Path()
      ..moveTo(size.width / 2, y - 5)
      ..lineTo(size.width / 2 + 7, y)
      ..lineTo(size.width / 2, y + 5)
      ..lineTo(size.width / 2 - 7, y)
      ..close();
    canvas.drawPath(diamond, Paint()..color = AppColors.gold);
  }

  @override
  bool shouldRepaint(_DividerPainter oldDelegate) => false;
}
