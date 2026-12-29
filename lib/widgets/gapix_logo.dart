import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Handcrafted geometric Gapix "Aperture-G" brand mark matching the Android
/// adaptive icon and Web SVG logo.
class GapixLogo extends StatelessWidget {
  const GapixLogo({super.key, this.size = 32, this.showBadge = true});

  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GapixLogoPainter(showBadge: showBadge)),
    );
  }
}

class _GapixLogoPainter extends CustomPainter {
  const _GapixLogoPainter({required this.showBadge});

  final bool showBadge;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.save();
    canvas.scale(s, s);

    if (showBadge) {
      final bgRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 64, 64),
        const Radius.circular(16),
      );
      canvas.drawRRect(
        bgRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF281548), Color(0xFF150A28)],
          ).createShader(const Rect.fromLTWH(0, 0, 64, 64)),
      );
    }

    // Subtle viewfinder corner brackets.
    final tickPaint = Paint()
      ..color = const Color(0xFF7B5DC0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final ticks = Path()
      ..moveTo(12, 18)
      ..lineTo(12, 12)
      ..lineTo(18, 12)
      ..moveTo(46, 12)
      ..lineTo(52, 12)
      ..lineTo(52, 18)
      ..moveTo(52, 46)
      ..lineTo(52, 52)
      ..lineTo(46, 52)
      ..moveTo(18, 52)
      ..lineTo(12, 52)
      ..lineTo(12, 46);
    canvas.drawPath(ticks, tickPaint);

    // Geometric Aperture-G body.
    final gPaint = Paint()
      ..color = const Color(0xFFC6AFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final gPath = Path()
      ..addArc(
        Rect.fromCircle(center: const Offset(31, 34), radius: 15),
        -math.pi * 0.24,
        -math.pi * 1.72,
      )
      ..lineTo(32, 34);
    canvas.drawPath(gPath, gPaint);

    // Inner lens highlight arc.
    final hlPaint = Paint()
      ..color = const Color(0xFFF3ECFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(31, 34), radius: 11.2),
      -math.pi * 0.85,
      math.pi * 0.44,
      false,
      hlPaint,
    );

    // Coral-rose pixel spark sitting in the G aperture notch.
    final sparkRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(38.5, 13.5, 12, 12),
      const Radius.circular(3.2),
    );
    canvas.drawRRect(sparkRect, Paint()..color = const Color(0xFFFFA4CA));
    canvas.drawCircle(
      const Offset(42.8, 17.8),
      1.6,
      Paint()..color = const Color(0xFFFFF2F8),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_GapixLogoPainter old) => old.showBadge != showBadge;
}
