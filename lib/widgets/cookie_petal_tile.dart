import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import 'privacy_blur.dart';
import '../services/gallery_channel.dart';

class CookiePetalClipper extends CustomClipper<Path> {
  const CookiePetalClipper(this.progress);

  final double progress;

  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    final r = math.min(w, h) * 0.5;
    if (progress <= 0.001) {
      path.addRect(Offset.zero & size);
      return path;
    }
    const steps = 120;
    for (var i = 0; i < steps; i++) {
      final a = i * (2 * math.pi / steps);
      final cx = math.cos(a);
      final sy = math.sin(a);
      final square = 1.0 / math.max(cx.abs(), sy.abs());
      final petal = 0.79 + 0.063 * math.cos(10 * a);
      final t = r * ((1.0 - progress) * square + progress * petal);
      final px = w * 0.5 + cx * t;
      final py = h * 0.5 + sy * t;
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CookiePetalClipper oldClipper) =>
      oldClipper.progress != progress;
}

class CookiePetalTile extends StatefulWidget {
  const CookiePetalTile({
    super.key,
    required this.item,
    required this.backend,
    required this.marked,
    required this.selectionActive,
    required this.onTap,
    this.onLongPress,
    this.borderRadius = 6,
    this.showDuration = true,
    this.favorite = false,
    this.blurred = false,
  });

  final MediaItem item;
  final GalleryBackend backend;
  final bool marked;
  final bool selectionActive;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final double borderRadius;
  final bool showDuration;
  final bool favorite;
  final bool blurred;

  @override
  State<CookiePetalTile> createState() => _CookiePetalTileState();
}

class _CookiePetalTileState extends State<CookiePetalTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      value: widget.marked ? 1.0 : 0.0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(CookiePetalTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.marked != oldWidget.marked) {
      if (widget.marked) {
        HapticFeedback.selectionClick();
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: Semantics(
        button: true,
        selected: widget.marked,
        label: widget.item.name,
        child: GestureDetector(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          behavior: HitTestBehavior.opaque,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              final p = _animation.value;
              return Container(
                decoration: BoxDecoration(
                  color: p > 0
                      ? Color.lerp(
                          scheme.surfaceContainerHigh,
                          scheme.primaryContainer,
                          p,
                        )
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    p <= 0.001
                        ? child!
                        : ClipPath(
                            clipper: CookiePetalClipper(p),
                            child: Transform.scale(
                              scale: 1.0 - (0.12 * p),
                              child: child,
                            ),
                          ),
                    if (widget.favorite)
                      const Positioned(
                        left: 6,
                        bottom: 5,
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 15,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 4, color: Colors.black54),
                          ],
                        ),
                      ),
                    if (widget.showDuration && widget.item.isVideo)
                      Positioned(
                        right: 5,
                        top: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.play_arrow_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                widget.item.formattedDuration,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (widget.item.isMotion ||
                        widget.item.isGif ||
                        widget.item.isRaw)
                      Positioned(
                        right: 5,
                        top: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.item.isMotion) ...[
                                const Icon(
                                  Icons.motion_photos_on_rounded,
                                  size: 11,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 2),
                              ],
                              Text(
                                widget.item.isMotion
                                    ? 'LIVE'
                                    : widget.item.isGif
                                    ? 'GIF'
                                    : 'RAW',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (widget.selectionActive || p > 0.01)
                      Positioned(
                        left: 6,
                        top: 6,
                        child: AnimatedOpacity(
                          opacity: widget.selectionActive || widget.marked
                              ? 1.0
                              : 0.0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeInOut,
                          child: Transform.scale(
                            scale: 0.88 + 0.12 * p,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeInOutCubic,
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.marked
                                    ? scheme.primary
                                    : Colors.black.withValues(alpha: 0.35),
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: widget.marked ? 0.95 : 0.85,
                                  ),
                                  width: 1.8,
                                ),
                              ),
                              child: AnimatedOpacity(
                                opacity: widget.marked ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeInOut,
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: scheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
            child: widget.blurred
                ? PrivacyBlur(id: widget.item.id, backend: widget.backend)
                : Image(
                    key: ValueKey(widget.item.id),
                    image: GapixImageProvider(
                      backend: widget.backend,
                      id: widget.item.id,
                      size: 400,
                    ),
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => Center(
                      child: Icon(
                        widget.item.isVideo
                            ? Icons.videocam_off_outlined
                            : Icons.broken_image_outlined,
                        color: scheme.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                    filterQuality: FilterQuality.low,
                    frameBuilder: (context, child, frame, wasSync) {
                      if (wasSync || frame != null) return child;
                      return ColoredBox(color: scheme.surfaceContainerHigh);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
