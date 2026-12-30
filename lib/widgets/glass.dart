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
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(color: dark ? Colors.white24 : Colors.white70),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    dark ? Colors.white12 : Colors.white54,
                    c.surface.withValues(alpha: .8),
                  ),
                  c.surface.withValues(alpha: sheet ? .88 : .58),
                  c.primaryContainer.withValues(alpha: sheet ? .9 : .44),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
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
              ? const [Color(0xff162f47), Color(0xff101427), Color(0xff292145)]
              : const [Color(0xffd1ebff), Color(0xfff6f9ff), Color(0xffe3dfff)],
        ),
      ),
      child: child,
    );
  }
}
