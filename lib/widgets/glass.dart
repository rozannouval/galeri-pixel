import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

class GlassMode extends InheritedWidget {
  const GlassMode({super.key, required this.enabled, required super.child});
  final bool enabled;
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassMode>()?.enabled ?? false;
  @override
  bool updateShouldNotify(GlassMode oldWidget) => enabled != oldWidget.enabled;
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 24,
    this.fallback,
    this.sheet = false,
  });
  final Widget child;
  final Color? fallback;
  final double radius;
  final bool sheet;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final r = sheet
        ? BorderRadius.vertical(top: Radius.circular(radius))
        : BorderRadius.circular(radius);
    if (!GlassMode.of(context)) {
      return sheet
          ? child
          : Material(
              color: fallback ?? c.surfaceContainer,
              borderRadius: r,
              clipBehavior: Clip.antiAlias,
              child: child,
            );
    }
    final dark = c.brightness == Brightness.dark;
    final panel = ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(
                color: dark
                    ? const Color(0x2EFFFFFF)
                    : const Color(0xE6FFFFFF),
                width: dark ? 0.9 : 1.2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? [
                        Color.alphaBlend(
                          Colors.white10,
                          c.surface.withValues(alpha: sheet ? .90 : .74),
                        ),
                        c.surface.withValues(alpha: sheet ? .88 : .60),
                        c.primaryContainer.withValues(alpha: sheet ? .70 : .38),
                      ]
                    : sheet
                    ? const [Color(0xD4FFFFFF), Color(0xBCEEF4FC)]
                    : const [
                        Color(0xA6FFFFFF),
                        Color(0x64FFFFFF),
                        Color(0x88F2F7FF),
                      ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
    if (sheet) return panel;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: dark
            ? const [
                BoxShadow(
                  color: Color(0x36000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x1F0F2447),
                  blurRadius: 26,
                  offset: Offset(0, 10),
                ),
                BoxShadow(
                  color: Color(0x0D0F2447),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
      ),
      child: panel,
    );
  }
}

class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!GlassMode.of(context)) {
      return DecoratedBox(decoration: const BoxDecoration(), child: child);
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (dark) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF102038), Color(0xFF0A101E), Color(0xFF171A30)],
          ),
        ),
        child: child,
      );
    }
    return CustomPaint(
      painter: const _LightGlassCausticPainter(),
      child: child,
    );
  }
}

class _LightGlassCausticPainter extends CustomPainter {
  const _LightGlassCausticPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Cool pearl-blue daylight base so frosted white glass clearly separates and refracts.
    canvas.drawRect(rect, Paint()..color = const Color(0xFFDCE6F4));

    void wash(Offset center, double radius, Color color) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    final longest = size.longestSide;
    wash(
      Offset(size.width * 0.14, size.height * 0.08),
      longest * 0.56,
      const Color(0xE0B9D6FA),
    );
    wash(
      Offset(size.width * 0.88, size.height * 0.34),
      longest * 0.50,
      const Color(0xC8F7EFE4),
    );
    wash(
      Offset(size.width * 0.22, size.height * 0.92),
      longest * 0.54,
      const Color(0xCCC4D8F2),
    );
    wash(
      Offset(size.width * 0.78, size.height * 0.86),
      longest * 0.42,
      const Color(0x88E5EEFA),
    );
  }

  @override
  bool shouldRepaint(_LightGlassCausticPainter old) => false;
}
