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
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(
                color: dark
                    ? const Color(0x2EFFFFFF)
                    : const Color(0x180F172A),
                width: 0.9,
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
                    ? const [Color(0xF2FFFFFF), Color(0xE6F4F7FC)]
                    : const [
                        Color(0xE0FFFFFF),
                        Color(0xB8FFFFFF),
                        Color(0xCCF3F6FB),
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
                  color: Color(0x100F172A),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x080F172A),
                  blurRadius: 3,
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
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF102038), Color(0xFF0A101E), Color(0xFF171A30)]
              : const [Color(0xFFF3F5F9), Color(0xFFEAEEF5), Color(0xFFF7F8FB)],
        ),
      ),
      child: child,
    );
  }
}
