import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Social-media style offline font presets inspired by Google Photos & Instagram.
class EditorFontPreset {
  const EditorFontPreset({
    required this.name,
    required this.family,
    this.weight = FontWeight.w600,
    this.style = FontStyle.normal,
    this.letterSpacing = 0.0,
    this.pillBackground = false,
  });

  final String name;
  final String family;
  final FontWeight weight;
  final FontStyle style;
  final double letterSpacing;
  final bool pillBackground;
}

const List<EditorFontPreset> kSocialFonts = [
  EditorFontPreset(
    name: 'Klasik',
    family: 'Roboto',
    weight: FontWeight.w600,
  ),
  EditorFontPreset(
    name: 'Elegan',
    family: 'serif',
    weight: FontWeight.w500,
    style: FontStyle.italic,
    letterSpacing: 0.4,
  ),
  EditorFontPreset(
    name: 'Kasual',
    family: 'cursive',
    weight: FontWeight.w600,
    letterSpacing: 0.3,
  ),
  EditorFontPreset(
    name: 'Tebal',
    family: 'sans-serif-black',
    weight: FontWeight.w900,
    letterSpacing: -0.4,
  ),
  EditorFontPreset(
    name: 'Vintage',
    family: 'monospace',
    weight: FontWeight.w700,
    letterSpacing: 1.2,
  ),
  EditorFontPreset(
    name: 'Modern',
    family: 'sans-serif-light',
    weight: FontWeight.w400,
    letterSpacing: 2.2,
  ),
  EditorFontPreset(
    name: 'Padat',
    family: 'sans-serif-condensed',
    weight: FontWeight.w800,
    letterSpacing: 0.2,
  ),
  EditorFontPreset(
    name: 'Pita',
    family: 'sans-serif-medium',
    weight: FontWeight.w700,
    pillBackground: true,
  ),
];

const List<Color> kCaptionColors = [
  Colors.white,
  Colors.black,
  Color(0xFFFFD54F),
  Color(0xFFFF85B3),
  Color(0xFF4DD0E1),
  Color(0xFF81C784),
  Color(0xFFB39DDB),
  Color(0xFFFF8A65),
  Color(0xFFEF5350),
  Color(0xFFDCE775),
];

EditorFontPreset fontPresetByName(String name) {
  for (final f in kSocialFonts) {
    if (f.name == name) return f;
  }
  return kSocialFonts.first;
}

TextAlign nextCaptionAlign(TextAlign current) => switch (current) {
  TextAlign.left => TextAlign.center,
  TextAlign.center => TextAlign.right,
  TextAlign.right => TextAlign.justify,
  _ => TextAlign.left,
};

IconData captionAlignIcon(TextAlign align) => switch (align) {
  TextAlign.left => Icons.format_align_left_rounded,
  TextAlign.right => Icons.format_align_right_rounded,
  TextAlign.justify => Icons.format_align_justify_rounded,
  _ => Icons.format_align_center_rounded,
};

String captionAlignLabel(TextAlign align) => switch (align) {
  TextAlign.left => 'Rata kiri',
  TextAlign.right => 'Rata kanan',
  TextAlign.justify => 'Rata kiri-kanan',
  _ => 'Rata tengah',
};

class EditorCaption {
  EditorCaption(this.text);

  static const double minScale = 0.03;
  static const double maxScale = 0.48;

  String text;
  String font = 'Klasik';
  Color color = Colors.white;
  TextAlign align = TextAlign.center;
  double scale = 0.095;
  Offset center = const Offset(0.5, 0.5);
}

TextPainter _layoutCaption(EditorCaption l, Size size) {
  final preset = fontPresetByName(l.font);
  final pixels = (l.scale * size.shortestSide).clamp(8.0, size.shortestSide * 0.65);
  final maxW = math.max(16.0, size.width * 0.90);
  final style = TextStyle(
    color: l.color,
    fontFamily: preset.family,
    fontSize: pixels,
    fontWeight: preset.weight,
    fontStyle: preset.style,
    letterSpacing: preset.letterSpacing,
    height: 1.18,
    shadows: preset.pillBackground
        ? null
        : [
            Shadow(
              color: Colors.black54,
              blurRadius: pixels * 0.12,
              offset: Offset(0, pixels * 0.04),
            ),
          ],
  );

  double minW = 0;
  if (l.align == TextAlign.justify) {
    minW = maxW;
  } else if (l.align == TextAlign.left || l.align == TextAlign.right) {
    final probe = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: l.align,
      text: TextSpan(text: l.text, style: style),
    )..layout(maxWidth: maxW);
    final naturalW = probe.width;
    probe.dispose();
    minW = math.min(maxW, math.max(naturalW, size.width * 0.65));
  }

  return TextPainter(
    textDirection: TextDirection.ltr,
    textAlign: l.align,
    text: TextSpan(text: l.text, style: style),
  )..layout(minWidth: minW, maxWidth: maxW);
}

/// Computes the exact drawn bounding box (in [size] coordinates) for [layer].
Rect captionBoxFor(EditorCaption layer, Size size) {
  final painter = _layoutCaption(layer, size);
  final padH = layer.font == 'Pita' ? size.shortestSide * 0.028 : 10.0;
  final padV = layer.font == 'Pita' ? size.shortestSide * 0.016 : 8.0;
  final boxW = painter.width + padH * 2;
  final boxH = painter.height + padV * 2;
  painter.dispose();
  final double left = (size.width * layer.center.dx - boxW / 2)
      .clamp(0.0, math.max(0.0, size.width - boxW))
      .toDouble();
  final double top = (size.height * layer.center.dy - boxH / 2)
      .clamp(0.0, math.max(0.0, size.height - boxH))
      .toDouble();
  return Rect.fromLTWH(left, top, boxW, boxH);
}

class EditorCaptionPainter extends CustomPainter {
  const EditorCaptionPainter(this.layers, {this.selectedIndex});

  final List<EditorCaption> layers;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (layers.isEmpty || size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < layers.length; i++) {
      final l = layers[i];
      final preset = fontPresetByName(l.font);
      final painter = _layoutCaption(l, size);
      final padH = preset.pillBackground ? size.shortestSide * 0.028 : 10.0;
      final padV = preset.pillBackground ? size.shortestSide * 0.016 : 8.0;
      final boxW = painter.width + padH * 2;
      final boxH = painter.height + padV * 2;
      final double left = (size.width * l.center.dx - boxW / 2)
          .clamp(0.0, math.max(0.0, size.width - boxW))
          .toDouble();
      final double top = (size.height * l.center.dy - boxH / 2)
          .clamp(0.0, math.max(0.0, size.height - boxH))
          .toDouble();
      final box = Rect.fromLTWH(left, top, boxW, boxH);

      if (preset.pillBackground) {
        final isDarkText = l.color.computeLuminance() < 0.35;
        final bg = isDarkText
            ? const Color(0xE6FFFFFF)
            : const Color(0xCC140A24);
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, Radius.circular(size.shortestSide * 0.025)),
          Paint()..color = bg,
        );
      }

      painter.paint(canvas, Offset(left + padH, top + padV));
      painter.dispose();

      if (selectedIndex == i) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(8)),
          Paint()
            ..color = Colors.white70
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(EditorCaptionPainter oldDelegate) => true;
}

Future<Uint8List> renderCaptionsPng(
  List<EditorCaption> layers,
  double aspect, {
  int maxSide = 2048,
}) async {
  final safeAspect = aspect.isFinite && aspect > 0 ? aspect : 1.0;
  final width = (maxSide * math.min(1.0, safeAspect)).round().clamp(1, maxSide);
  final height =
      (maxSide * math.min(1.0, 1.0 / safeAspect)).round().clamp(1, maxSide);
  final recorder = ui.PictureRecorder();
  EditorCaptionPainter(layers)
      .paint(Canvas(recorder), Size(width.toDouble(), height.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  try {
    return (await image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  } finally {
    image.dispose();
  }
}

/// Interactive delete badge placed at the top-left corner of the selected caption box.
class CaptionDeleteBadge extends StatelessWidget {
  const CaptionDeleteBadge({
    super.key,
    required this.cropRect,
    required this.caption,
    required this.onDelete,
  });

  final Rect cropRect;
  final EditorCaption caption;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final box = captionBoxFor(caption, cropRect.size);
    final double left = (cropRect.left + box.left - 18)
        .clamp(0.0, math.max(0.0, cropRect.right - 36))
        .toDouble();
    final double top = (cropRect.top + box.top - 18)
        .clamp(0.0, math.max(0.0, cropRect.bottom - 36))
        .toDouble();
    return Positioned(
      left: left,
      top: top,
      child: Material(
        color: const Color(0xE61A1026),
        shape: const CircleBorder(side: BorderSide(color: Colors.white54)),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onDelete,
          child: const SizedBox(
            width: 34,
            height: 34,
            child: Tooltip(
              message: 'Hapus teks',
              child: Icon(
                Icons.delete_outline_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Google Photos M3 Expressive style text toolbar (matching reference screenshot 1):
/// - Size slider (`0.03..0.48`) + 2-finger pinch hint
/// - Font strip with left circular alignment toggle OR color palette strip
/// - Center capsule `[Keyboard | Aa active pink pill | Color palette]`
class EditorTextToolbar extends StatefulWidget {
  const EditorTextToolbar({
    super.key,
    required this.captions,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.onAddText,
    required this.onEditText,
    required this.onDeleteText,
    required this.onChanged,
    this.showBottomCapsule = true,
  });

  final List<EditorCaption> captions;
  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onAddText;
  final VoidCallback onEditText;
  final VoidCallback onDeleteText;
  final VoidCallback onChanged;
  final bool showBottomCapsule;

  @override
  State<EditorTextToolbar> createState() => _EditorTextToolbarState();
}

class _EditorTextToolbarState extends State<EditorTextToolbar> {
  // 0 = font & align, 1 = color palette
  int _subMode = 0;

  EditorCaption get _active => widget.captions[widget.selectedIndex];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasText = widget.captions.isNotEmpty;
    final pillBg = scheme.surfaceContainerHigh;
    final activePill = scheme.primaryContainer;
    final onActivePill = scheme.onPrimaryContainer;
    final accent = scheme.tertiaryContainer;
    final onAccent = scheme.onTertiaryContainer;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasText)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 12, 0),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(
                    '${(_active.scale * 100).round()}%',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _active.scale.clamp(
                      EditorCaption.minScale,
                      EditorCaption.maxScale,
                    ),
                    min: EditorCaption.minScale,
                    max: EditorCaption.maxScale,
                    onChanged: (v) {
                      _active.scale = v;
                      widget.onChanged();
                    },
                  ),
                ),
                Tooltip(
                  message: 'Ubah teks',
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onEditText,
                    icon: Icon(
                      Icons.edit_outlined,
                      color: scheme.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Hapus teks',
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onDeleteText,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (!hasText)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: onAccent,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 22),
              ),
              onPressed: widget.onAddText,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah teks'),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'Cubit dengan 2 jari untuk mengubah ukuran · ${captionAlignLabel(_active.align)}',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11),
            ),
          ),
          SizedBox(
            height: 48,
            child: _subMode == 0
                ? Row(
                    children: [
                      const SizedBox(width: 12),
                      Tooltip(
                        message: captionAlignLabel(_active.align),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _active.align = nextCaptionAlign(_active.align);
                            widget.onChanged();
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: pillBg,
                            ),
                            child: Icon(
                              captionAlignIcon(_active.align),
                              color: scheme.onSurface,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(right: 14),
                          itemCount: kSocialFonts.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (_, i) {
                            final f = kSocialFonts[i];
                            final selected = _active.font == f.name;
                            return Center(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _active.font = f.name;
                                  widget.onChanged();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected ? activePill : pillBg,
                                    borderRadius: BorderRadius.circular(
                                      selected ? 22 : 16,
                                    ),
                                  ),
                                  child: Text(
                                    f.name,
                                    style: TextStyle(
                                      color: selected
                                          ? onActivePill
                                          : scheme.onSurface,
                                      fontFamily: f.family,
                                      fontWeight: f.weight,
                                      fontStyle: f.style,
                                      letterSpacing: f.letterSpacing * 0.5,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                : ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      if (widget.captions.length > 1)
                        for (var i = 0; i < widget.captions.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Center(
                              child: ChoiceChip(
                                label: Text('#${i + 1}'),
                                selected: i == widget.selectedIndex,
                                onSelected: (_) => widget.onSelectIndex(i),
                              ),
                            ),
                          ),
                      for (final c in kCaptionColors)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Center(
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _active.color = c;
                                widget.onChanged();
                              },
                              child: AnimatedScale(
                                scale: _active.color.toARGB32() == c.toARGB32()
                                    ? 1.14
                                    : 1.0,
                                duration: const Duration(milliseconds: 160),
                                curve: Curves.easeOutCubic,
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: c,
                                    boxShadow:
                                        _active.color.toARGB32() == c.toARGB32()
                                        ? [
                                            BoxShadow(
                                              color: scheme.primary.withValues(
                                                alpha: 0.45,
                                              ),
                                              blurRadius: 8,
                                              spreadRadius: 1,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child:
                                      _active.color.toARGB32() == c.toARGB32()
                                      ? Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                          color: c.computeLuminance() < 0.35
                                              ? Colors.white
                                              : Colors.black,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
        if (widget.showBottomCapsule)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, 0, 4),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Tambah teks',
                    onPressed: widget.onAddText,
                    icon: Icon(
                      Icons.keyboard_alt_outlined,
                      color: scheme.onSurfaceVariant,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => setState(() => _subMode = 0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _subMode == 0 ? accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        Icons.text_fields_rounded,
                        color: _subMode == 0
                            ? onAccent
                            : scheme.onSurfaceVariant,
                        size: 21,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => setState(() => _subMode = 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _subMode == 1 ? accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        Icons.palette_outlined,
                        color: _subMode == 1
                            ? onAccent
                            : scheme.onSurfaceVariant,
                        size: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Expressive vertical tick-mark straighten ruler (`-45° .. +45°`), matching reference screenshot 2.
class StraightenRuler extends StatelessWidget {
  const StraightenRuler({
    super.key,
    required this.angle,
    required this.onChanged,
    this.minAngle = -45,
    this.maxAngle = 45,
  });

  final double angle;
  final ValueChanged<double> onChanged;
  final double minAngle;
  final double maxAngle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: () {
        HapticFeedback.mediumImpact();
        onChanged(0);
      },
      onHorizontalDragUpdate: (d) {
        final next = (angle - d.delta.dx * 0.25).clamp(minAngle, maxAngle);
        if (next.round() != angle.round()) {
          HapticFeedback.selectionClick();
        }
        onChanged(next);
      },
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: _RulerPainter(
            angle: angle,
            minorColor: scheme.onSurfaceVariant.withValues(alpha: 0.35),
            majorColor: scheme.onSurfaceVariant.withValues(alpha: 0.78),
            needleColor: scheme.primary,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.angle,
    required this.minorColor,
    required this.majorColor,
    required this.needleColor,
  });

  final double angle;
  final Color minorColor;
  final Color majorColor;
  final Color needleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final midX = size.width / 2;
    final midY = size.height / 2;
    const pxPerDeg = 5.5;
    final minorPaint = Paint()
      ..color = minorColor
      ..strokeWidth = 1.2;
    final majorPaint = Paint()
      ..color = majorColor
      ..strokeWidth = 1.6;

    for (var deg = -45; deg <= 45; deg += 2) {
      final x = midX + (deg - angle) * pxPerDeg;
      if (x < 4 || x > size.width - 4) continue;
      final isMajor = deg % 10 == 0;
      final h = isMajor ? 16.0 : 8.0;
      canvas.drawLine(
        Offset(x, midY - h / 2),
        Offset(x, midY + h / 2),
        isMajor ? majorPaint : minorPaint,
      );
    }

    canvas.drawLine(
      Offset(midX, 4),
      Offset(midX, size.height - 4),
      Paint()
        ..color = needleColor
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.angle != angle ||
      old.needleColor != needleColor ||
      old.minorColor != minorColor;
}
