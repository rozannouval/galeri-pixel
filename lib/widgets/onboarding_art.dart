import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'gapix_logo.dart';

Path _scallopPath(Offset center, double baseR, double amp, int lobes, double phase) {
  final path = Path();
  const steps = 120;
  for (var i = 0; i <= steps; i++) {
    final a = i * (2 * math.pi / steps);
    final r = baseR + amp * math.sin(lobes * a + phase);
    final px = center.dx + math.cos(a) * r;
    final py = center.dy + math.sin(a) * r;
    if (i == 0) {
      path.moveTo(px, py);
    } else {
      path.lineTo(px, py);
    }
  }
  path.close();
  return path;
}

/// Slide 1: Breathing morphing 10-petal M3 Expressive aura around GapixLogo + orbiting tonal pills.
class WelcomeEmblemStage extends StatefulWidget {
  const WelcomeEmblemStage({super.key});
  @override
  State<WelcomeEmblemStage> createState() => _WelcomeEmblemStageState();
}

class _WelcomeEmblemStageState extends State<WelcomeEmblemStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 240,
      height: 210,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(240, 210),
              painter: _WelcomePainter(phase: _c.value * 2 * math.pi, scheme: scheme),
            ),
            Transform.translate(
              offset: Offset(0, math.sin(_c.value * 2 * math.pi) * 5),
              child: child,
            ),
          ],
        ),
        child: const GapixLogo(size: 108),
      ),
    );
  }
}

class _WelcomePainter extends CustomPainter {
  const _WelcomePainter({required this.phase, required this.scheme});
  final double phase;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawPath(
      _scallopPath(c, 84, 7.5 + math.sin(phase) * 2, 10, phase * 0.5),
      Paint()..color = scheme.primaryContainer.withValues(alpha: 0.55),
    );
    canvas.drawPath(
      _scallopPath(c, 66, 4.5, 8, -phase * 0.7),
      Paint()..color = scheme.tertiaryContainer.withValues(alpha: 0.65),
    );
    final orbit = [
      (phase, 98.0, 7.0, scheme.primary),
      (phase + 2.1, 92.0, 5.5, scheme.tertiary),
      (phase + 4.2, 95.0, 6.0, scheme.secondary),
    ];
    for (final (a, r, rad, col) in orbit) {
      canvas.drawCircle(
        Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r * 0.78),
        rad,
        Paint()..color = col.withValues(alpha: 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(_WelcomePainter old) => old.phase != phase;
}

/// Slide 2: Layered bento photo/video cards with animated landscape motifs & morphing badge.
class GalleryMorphStage extends StatefulWidget {
  const GalleryMorphStage({super.key, required this.granted});
  final bool granted;

  @override
  State<GalleryMorphStage> createState() => _GalleryMorphStageState();
}

class _GalleryMorphStageState extends State<GalleryMorphStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 240,
      height: 210,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          size: const Size(240, 210),
          painter: _GalleryArtPainter(
            phase: _c.value * 2 * math.pi,
            granted: widget.granted,
            scheme: scheme,
          ),
        ),
      ),
    );
  }
}

class _GalleryArtPainter extends CustomPainter {
  const _GalleryArtPainter({
    required this.phase,
    required this.granted,
    required this.scheme,
  });
  final double phase;
  final bool granted;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final sway = math.sin(phase) * 4;

    // Back tilted card
    canvas.save();
    canvas.translate(cx - 34, cy + 6 - sway * 0.6);
    canvas.rotate(-0.14);
    final backRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-52, -62, 104, 124),
      const Radius.circular(24),
    );
    canvas.drawRRect(backRect, Paint()..color = scheme.secondaryContainer);
    canvas.drawCircle(
      const Offset(-18, -22),
      13,
      Paint()..color = scheme.tertiary.withValues(alpha: 0.7),
    );
    final mtn = Path()
      ..moveTo(-52, 40)
      ..lineTo(-10, -4)
      ..lineTo(22, 24)
      ..lineTo(52, -10)
      ..lineTo(52, 62)
      ..lineTo(-52, 62)
      ..close();
    canvas.save();
    canvas.clipRRect(backRect);
    canvas.drawPath(mtn, Paint()..color = scheme.primary.withValues(alpha: 0.35));
    canvas.restore();
    canvas.restore();

    // Front floating video card
    canvas.save();
    canvas.translate(cx + 30, cy - 4 + sway);
    canvas.rotate(0.09);
    final frontRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-54, -64, 108, 128),
      const Radius.circular(26),
    );
    canvas.drawRRect(
      frontRect.shift(const Offset(0, 8)),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
    canvas.drawRRect(frontRect, Paint()..color = scheme.primaryContainer);
    canvas.drawRRect(
      frontRect,
      Paint()
        ..color = scheme.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // Expressive play triangle
    final play = Path()
      ..moveTo(-12, -18)
      ..lineTo(20, 0)
      ..lineTo(-12, 18)
      ..close();
    canvas.drawPath(play, Paint()..color = scheme.onPrimaryContainer);
    // Bottom timeline bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-36, 36, 72, 6),
        const Radius.circular(3),
      ),
      Paint()..color = scheme.onPrimaryContainer.withValues(alpha: 0.2),
    );
    final prog = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(phase));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-36, 36, 72 * prog, 6),
        const Radius.circular(3),
      ),
      Paint()..color = scheme.primary,
    );
    canvas.restore();

    // Live scalloped status badge
    final badgeCenter = Offset(cx + 68, cy - 62 + sway * 0.5);
    canvas.drawPath(
      _scallopPath(badgeCenter, 22, 3.2, 8, phase * 0.8),
      Paint()..color = granted ? scheme.primary : scheme.tertiaryContainer,
    );
    final check = Path();
    if (granted) {
      check
        ..moveTo(badgeCenter.dx - 8, badgeCenter.dy + 1)
        ..lineTo(badgeCenter.dx - 2, badgeCenter.dy + 7)
        ..lineTo(badgeCenter.dx + 9, badgeCenter.dy - 6);
    } else {
      check
        ..moveTo(badgeCenter.dx, badgeCenter.dy - 7)
        ..lineTo(badgeCenter.dx, badgeCenter.dy + 3);
      canvas.drawCircle(
        Offset(badgeCenter.dx, badgeCenter.dy + 7),
        1.8,
        Paint()..color = scheme.onTertiaryContainer,
      );
    }
    canvas.drawPath(
      check,
      Paint()
        ..color = granted ? scheme.onPrimary : scheme.onTertiaryContainer
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_GalleryArtPainter old) =>
      old.phase != phase || old.granted != granted;
}

/// Slide 3: Phone <-> Laptop connected by animated traveling signal wave arcs.
class ShareLiveWaveStage extends StatefulWidget {
  const ShareLiveWaveStage({super.key});
  @override
  State<ShareLiveWaveStage> createState() => _ShareLiveWaveStageState();
}

class _ShareLiveWaveStageState extends State<ShareLiveWaveStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 260,
      height: 210,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          size: const Size(260, 210),
          painter: _ShareWavePainter(t: _c.value, scheme: scheme),
        ),
      ),
    );
  }
}

class _ShareWavePainter extends CustomPainter {
  const _ShareWavePainter({required this.t, required this.scheme});
  final double t;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2 + 6;
    // Soft backdrop blob
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width / 2, cy - 6), width: 230, height: 140),
      Paint()..color = scheme.primaryContainer.withValues(alpha: 0.42),
    );

    // Animated wireless arcs between phone & laptop
    final waveOrigin = Offset(86, cy - 6);
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3.0) % 1.0;
      final r = 18.0 + p * 68.0;
      final alpha = (1.0 - p) * 0.85;
      canvas.drawArc(
        Rect.fromCircle(center: waveOrigin, radius: r),
        -0.65,
        1.3,
        false,
        Paint()
          ..color = scheme.primary.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Phone vector
    final phone = RRect.fromRectAndRadius(
      Rect.fromLTWH(28, cy - 52, 54, 98),
      const Radius.circular(14),
    );
    canvas.drawRRect(phone, Paint()..color = scheme.surface);
    canvas.drawRRect(
      phone,
      Paint()
        ..color = scheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(37, cy - 34, 36, 46),
        const Radius.circular(8),
      ),
      Paint()..color = scheme.tertiaryContainer,
    );
    canvas.drawCircle(Offset(55, cy + 32), 4, Paint()..color = scheme.primary);

    // Laptop vector
    final screen = RRect.fromRectAndRadius(
      Rect.fromLTWH(134, cy - 42, 102, 70),
      const Radius.circular(12),
    );
    canvas.drawRRect(screen, Paint()..color = scheme.surface);
    canvas.drawRRect(
      screen,
      Paint()
        ..color = scheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // Mini gallery grid inside laptop
    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 3; c++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(146 + c * 27.0, cy - 30 + r * 24.0, 22, 19),
            const Radius.circular(5),
          ),
          Paint()
            ..color = (r + c).isEven
                ? scheme.secondaryContainer
                : scheme.tertiaryContainer,
        );
      }
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(122, cy + 31, 126, 9),
        const Radius.circular(5),
      ),
      Paint()..color = scheme.primary,
    );

    // 4-dot PIN pill above wave
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width / 2 - 4, cy - 72), width: 68, height: 26),
      const Radius.circular(13),
    );
    canvas.drawRRect(pill, Paint()..color = scheme.tertiaryContainer);
    for (var i = 0; i < 4; i++) {
      final lit = (t * 4).floor() >= i;
      canvas.drawCircle(
        Offset(size.width / 2 - 22 + i * 12, cy - 72),
        3.5,
        Paint()
          ..color = lit
              ? scheme.onTertiaryContainer
              : scheme.onTertiaryContainer.withValues(alpha: 0.25),
      );
    }
  }

  @override
  bool shouldRepaint(_ShareWavePainter old) => old.t != t;
}

/// Slide 4: Expressive rotating scalloped starburst & geometric ribbons.
class CelebrationStage extends StatefulWidget {
  const CelebrationStage({super.key});
  @override
  State<CelebrationStage> createState() => _CelebrationStageState();
}

class _CelebrationStageState extends State<CelebrationStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 240,
      height: 200,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          size: const Size(240, 200),
          painter: _CelebrationPainter(
            phase: _c.value * 2 * math.pi,
            scheme: scheme,
          ),
        ),
      ),
    );
  }
}

class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter({required this.phase, required this.scheme});
  final double phase;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawPath(
      _scallopPath(c, 74, 11, 12, phase * 0.6),
      Paint()..color = scheme.primaryContainer.withValues(alpha: 0.72),
    );
    canvas.drawPath(
      _scallopPath(c, 48, 7, 7, -phase * 0.8),
      Paint()..color = scheme.tertiaryContainer,
    );
    // Crisp 4-point center spark
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.sin(phase) * 0.14);
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final r = i.isEven ? 24.0 : 8.5;
      if (i == 0) {
        star.moveTo(math.cos(a) * r, math.sin(a) * r);
      } else {
        star.lineTo(math.cos(a) * r, math.sin(a) * r);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = scheme.onTertiaryContainer);
    canvas.restore();

    // Orbiting confetti pills
    final bits = [
      (phase + 0.4, 88.0, scheme.primary, 14.0),
      (phase + 1.9, 82.0, scheme.tertiary, 10.0),
      (phase + 3.5, 90.0, scheme.secondary, 12.0),
      (phase + 5.0, 84.0, scheme.primary, 9.0),
    ];
    for (final (a, dist, col, len) in bits) {
      final p = Offset(c.dx + math.cos(a) * dist, c.dy + math.sin(a) * dist * 0.72);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a + 0.8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: len, height: 6),
          const Radius.circular(3),
        ),
        Paint()..color = col,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter old) => old.phase != phase;
}

/// Slide 3: M3 Expressive animated notification bell, pulsing halo rings, and floating status pill.
class NotificationStage extends StatefulWidget {
  const NotificationStage({super.key, required this.granted});
  final bool granted;

  @override
  State<NotificationStage> createState() => _NotificationStageState();
}

class _NotificationStageState extends State<NotificationStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 240,
      height: 204,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final phase = _c.value * 2 * math.pi;
          final swing = math.sin(phase) * (widget.granted ? 0.06 : 0.14);
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(240, 204),
                painter: _NotificationPainter(
                  t: _c.value,
                  phase: phase,
                  granted: widget.granted,
                  scheme: scheme,
                ),
              ),
              Transform.rotate(
                angle: swing,
                alignment: const Alignment(0, -0.6),
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: widget.granted
                        ? scheme.primaryContainer
                        : scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(
                    widget.granted
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_outlined,
                    size: 42,
                    color: widget.granted
                        ? scheme.onPrimaryContainer
                        : scheme.onTertiaryContainer,
                  ),
                ),
              ),
              Positioned(
                top: 28 + math.sin(phase) * 3,
                right: 26,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: widget.granted
                        ? scheme.primary
                        : scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.granted
                            ? Icons.check_rounded
                            : Icons.wifi_tethering_rounded,
                        size: 14,
                        color: widget.granted
                            ? scheme.onPrimary
                            : scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.granted ? 'Aktif' : 'Live',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: widget.granted
                              ? scheme.onPrimary
                              : scheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationPainter extends CustomPainter {
  const _NotificationPainter({
    required this.t,
    required this.phase,
    required this.granted,
    required this.scheme,
  });

  final double t;
  final double phase;
  final bool granted;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawPath(
      _scallopPath(c, 74, 7, 10, phase * 0.45),
      Paint()
        ..color = (granted ? scheme.primaryContainer : scheme.tertiaryContainer)
            .withValues(alpha: 0.42),
    );
    for (var i = 0; i < 2; i++) {
      final wave = (t + i * 0.5) % 1.0;
      final r = 46.0 + wave * 56.0;
      final alpha = (1.0 - wave) * 0.42;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = (granted ? scheme.primary : scheme.tertiary).withValues(
            alpha: alpha,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
  }

  @override
  bool shouldRepaint(_NotificationPainter old) =>
      old.t != t || old.granted != granted;
}
