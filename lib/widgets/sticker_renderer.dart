import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Merender stiker dekoratif, washi tape, doodle, dan ornamen vektor di kanvas scrapbook.
class StickerRenderer extends StatelessWidget {
  final String stickerId;
  final Color color;
  final double width;
  final double height;

  const StickerRenderer({
    super.key,
    required this.stickerId,
    required this.color,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (stickerId.startsWith('washi_')) {
      return CustomPaint(
        size: Size(width, height),
        painter: _WashiTapePainter(color: color),
      );
    }

    switch (stickerId) {
      case 'star_sparkle':
        return CustomPaint(
          size: Size(width, height),
          painter: _SparklePainter(color: color),
        );
      case 'star_outline':
        return Icon(Icons.star_rounded, color: color, size: math.min(width, height));
      case 'star_shooting':
        return Icon(Icons.auto_awesome_rounded, color: color, size: math.min(width, height));
      case 'heart_solid':
        return Icon(Icons.favorite_rounded, color: color, size: math.min(width, height));
      case 'heart_double':
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(-width * 0.12, -height * 0.08),
              child: Icon(Icons.favorite_rounded, color: color, size: math.min(width, height) * 0.72),
            ),
            Transform.translate(
              offset: Offset(width * 0.15, height * 0.12),
              child: Icon(Icons.favorite_rounded, color: color.withValues(alpha: 0.75), size: math.min(width, height) * 0.5),
            ),
          ],
        );
      case 'flower_daisy':
        return CustomPaint(
          size: Size(width, height),
          painter: _DaisyPainter(petalColor: color),
        );
      case 'flower_tulip':
        return Icon(Icons.local_florist_rounded, color: color, size: math.min(width, height));
      case 'flower_clover':
        return Icon(Icons.eco_rounded, color: color, size: math.min(width, height));
      case 'doodle_smile':
        return Icon(Icons.sentiment_very_satisfied_rounded, color: color, size: math.min(width, height));
      case 'doodle_cloud':
        return Icon(Icons.cloud_rounded, color: color, size: math.min(width, height));
      case 'doodle_rainbow':
        return CustomPaint(
          size: Size(width, height),
          painter: _RainbowPainter(baseColor: color),
        );
      case 'doodle_camera':
        return Icon(Icons.photo_camera_rounded, color: color, size: math.min(width, height));
      case 'doodle_ticket':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            border: Border.all(color: color, width: 1.8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.confirmation_number_rounded, color: color, size: 18),
                const SizedBox(width: 4),
                Text(
                  'ADMIT ONE',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      case 'doodle_stamp':
        return Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Icon(Icons.verified_rounded, color: color, size: math.min(width, height) * 0.55),
          ),
        );
      case 'ornament_ribbon':
        return Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Center(
            child: Icon(Icons.bookmark_rounded, color: color, size: math.min(width, height) * 0.6),
          ),
        );
      case 'ornament_crown':
        return Icon(Icons.workspace_premium_rounded, color: color, size: math.min(width, height));
      default:
        return Icon(Icons.auto_awesome_rounded, color: color, size: math.min(width, height));
    }
  }
}

class _WashiTapePainter extends CustomPainter {
  final Color color;
  _WashiTapePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.72);
    final path = Path()
      ..moveTo(4, 0)
      ..lineTo(size.width - 4, 0)
      ..lineTo(size.width, size.height * 0.25)
      ..lineTo(size.width - 5, size.height * 0.5)
      ..lineTo(size.width, size.height * 0.75)
      ..lineTo(size.width - 4, size.height)
      ..lineTo(4, size.height)
      ..lineTo(0, size.height * 0.75)
      ..lineTo(5, size.height * 0.5)
      ..lineTo(0, size.height * 0.25)
      ..close();
    canvas.drawPath(path, paint);

    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 2;
    for (double x = 10; x < size.width - 6; x += 14) {
      canvas.drawLine(Offset(x, 3), Offset(x + 6, size.height - 3), stripePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WashiTapePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SparklePainter extends CustomPainter {
  final Color color;
  _SparklePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy);
    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx, cy, cx + r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy + r)
      ..quadraticBezierTo(cx, cy, cx - r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DaisyPainter extends CustomPainter {
  final Color petalColor;
  _DaisyPainter({required this.petalColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy) * 0.34;
    final petalPaint = Paint()..color = petalColor.withValues(alpha: 0.85);
    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi) / 3;
      final px = cx + math.cos(angle) * r * 1.15;
      final py = cy + math.sin(angle) * r * 1.15;
      canvas.drawCircle(Offset(px, py), r * 0.72, petalPaint);
    }
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.7,
      Paint()..color = const Color(0xFFFFD54F),
    );
  }

  @override
  bool shouldRepaint(covariant _DaisyPainter oldDelegate) =>
      oldDelegate.petalColor != petalColor;
}

class _RainbowPainter extends CustomPainter {
  final Color baseColor;
  _RainbowPainter({required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      baseColor,
      const Color(0xFFF5A623),
      const Color(0xFF159E9A),
      const Color(0xFFBBA8E9),
    ];
    final center = Offset(size.width / 2, size.height * 0.82);
    for (int i = 0; i < colors.length; i++) {
      final radius = (size.width * 0.44) - (i * 5.0);
      if (radius <= 4) break;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        math.pi,
        math.pi,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RainbowPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor;
}
