import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../utils/color_matrix.dart';
import 'editor_text_layer.dart';
import 'glass.dart';

enum _EditorTab { pangkas, sesuaikan, filter, buramkan, mask, markup, text }

enum _BlurMode { full, radial, brush }

class _Mask {
  Offset center = const Offset(.5, .5);
  double radius = .35;
  final values = [.25, 0.0, 0.0, 0.0];
  List<double> get matrix => PhotoColorMatrix.compose(
    brightness: values[0],
    contrast: values[1],
    saturation: values[2],
    warmth: values[3],
  );
  Map<String, dynamic> payload() => {
    'x': center.dx,
    'y': center.dy,
    'radius': radius,
    'matrix': matrix,
  };
}

enum _AdjustKey {
  kecerahan,
  kontras,
  saturasi,
  kehangatan,
  sorotan,
  bayangan,
  vignette,
}

enum _AspectChoice { bebas, asli, r1x1, r4x3, r3x4, r16x9, r9x16 }

extension _AdjustMeta on _AdjustKey {
  String get label => switch (this) {
    _AdjustKey.kecerahan => 'Kecerahan',
    _AdjustKey.kontras => 'Kontras',
    _AdjustKey.saturasi => 'Saturasi',
    _AdjustKey.kehangatan => 'Kehangatan',
    _AdjustKey.sorotan => 'Sorotan',
    _AdjustKey.bayangan => 'Bayangan',
    _AdjustKey.vignette => 'Vignette',
  };

  IconData get icon => switch (this) {
    _AdjustKey.kecerahan => Icons.brightness_6_outlined,
    _AdjustKey.kontras => Icons.contrast_rounded,
    _AdjustKey.saturasi => Icons.palette_outlined,
    _AdjustKey.kehangatan => Icons.thermostat_rounded,
    _AdjustKey.sorotan => Icons.wb_sunny_outlined,
    _AdjustKey.bayangan => Icons.brightness_low_outlined,
    _AdjustKey.vignette => Icons.vignette_outlined,
  };

  double get min => this == _AdjustKey.vignette ? 0.0 : -1.0;
}

extension _AspectMeta on _AspectChoice {
  String get label => switch (this) {
    _AspectChoice.bebas => 'Bebas',
    _AspectChoice.asli => 'Asli',
    _AspectChoice.r1x1 => '1:1',
    _AspectChoice.r4x3 => '4:3',
    _AspectChoice.r3x4 => '3:4',
    _AspectChoice.r16x9 => '16:9',
    _AspectChoice.r9x16 => '9:16',
  };

  double? ratioFor(double imageAspect) => switch (this) {
    _AspectChoice.bebas => null,
    _AspectChoice.asli => imageAspect,
    _AspectChoice.r1x1 => 1.0,
    _AspectChoice.r4x3 => 4.0 / 3.0,
    _AspectChoice.r3x4 => 3.0 / 4.0,
    _AspectChoice.r16x9 => 16.0 / 9.0,
    _AspectChoice.r9x16 => 9.0 / 16.0,
  };
}

class _MarkupStroke {
  _MarkupStroke({
    required this.color,
    required this.widthRatio,
    required this.alpha,
    required this.points,
  });

  final int color;
  final double widthRatio;
  final double alpha;
  final List<Offset> points;

  Map<String, dynamic> toPayload() => {
    'color': color,
    'width': widthRatio,
    'alpha': alpha,
    'points': [
      for (final p in points) [p.dx.clamp(0.0, 1.0), p.dy.clamp(0.0, 1.0)],
    ],
  };
}

class PhotoEditorScreen extends StatefulWidget {
  const PhotoEditorScreen({
    super.key,
    required this.item,
    required this.backend,
  });

  final MediaItem item;
  final GalleryBackend backend;

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  static const List<Color> _swatches = [
    Color(0xFFFFFFFF),
    Color(0xFFFFA4CA),
    Color(0xFFFF5252),
    Color(0xFFFFD740),
    Color(0xFF69F0AE),
    Color(0xFF40C4FF),
    Color(0xFF000000),
  ];

  _EditorTab _tab = _EditorTab.pangkas;
  _AdjustKey _adjustKey = _AdjustKey.kecerahan;
  _AspectChoice _aspect = _AspectChoice.bebas;
  bool _straightenOpen = false;
  bool _saving = false;
  bool _draggingCrop = false;

  // Geometry state (normalized crop in post-rotate/flip/straighten space).
  int _rotateTurns = 0;
  bool _flipH = false;
  double _straighten = 0.0;
  Rect _crop = const Rect.fromLTWH(0, 0, 1, 1);

  // Image natural aspect ratio (resolved from ImageStream).
  double _rawAspect = 4 / 3;
  ImageStream? _infoStream;
  ImageStreamListener? _infoListener;

  // Adjustments & Filter.
  final Map<_AdjustKey, double> _adj = {
    for (final k in _AdjustKey.values) k: 0.0,
  };
  FilterPreset _preset = FilterPreset.asli;

  final _masks = <_Mask>[];
  int _selected = 0, _parameter = 0;
  _Mask get _mask => _masks[_selected];
  static const _controls = ['Cahaya', 'Kontras', 'Saturasi', 'Suhu', 'Radius'];
  void _addMask() {
    _masks.add(_Mask());
    _selected = _masks.length - 1;
  }

  // Markup.
  final List<_MarkupStroke> _strokes = [];
  _MarkupStroke? _activeStroke;
  int _strokeRev = 0;
  int? _activePointer;
  bool _highlighter = false;
  Color _brushColor = _swatches[1];
  double _brushSize = 0.014;

  // Blur state.
  _BlurMode _blurMode = _BlurMode.radial;
  double _blurStrength = 0.0;
  Offset _blurCenter = const Offset(0.5, 0.5);
  double _blurRadius = 0.30;
  final double _blurBrushSize = 0.065;
  final List<_MarkupStroke> _blurStrokes = [];
  _MarkupStroke? _activeBlurStroke;
  int _blurRev = 0;
  int? _activeBlurPointer;

  // Drag tracking for crop handles.
  String? _activeHandle;

  double get _geoAspect =>
      (_rotateTurns % 2 == 0) ? _rawAspect : (1.0 / _rawAspect);

  bool get _isDirty {
    if (_rotateTurns != 0 || _flipH || _straighten.abs() > 0.05) return true;
    if ((_crop.left > 0.005) ||
        (_crop.top > 0.005) ||
        (_crop.right < 0.995) ||
        (_crop.bottom < 0.995)) {
      return true;
    }
    if (_preset != FilterPreset.asli) return true;
    if (_adj.values.any((v) => v.abs() > 0.005)) return true;
    if (_captions.isNotEmpty || _masks.isNotEmpty || _strokes.isNotEmpty) {
      return true;
    }
    if (_blurStrength > 0.02 &&
        (_blurMode != _BlurMode.brush || _blurStrokes.isNotEmpty)) {
      return true;
    }
    return false;
  }

  List<double> _currentMatrix() => PhotoColorMatrix.compose(
    brightness: _adj[_AdjustKey.kecerahan]!,
    contrast: _adj[_AdjustKey.kontras]!,
    saturation: _adj[_AdjustKey.saturasi]!,
    warmth: _adj[_AdjustKey.kehangatan]!,
    highlights: _adj[_AdjustKey.sorotan]!,
    shadows: _adj[_AdjustKey.bayangan]!,
    preset: _preset,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_infoStream == null) {
      final provider = GapixImageProvider(
        backend: widget.backend,
        id: widget.item.id,
        full: true,
        size: 1600,
      );
      final stream = provider.resolve(createLocalImageConfiguration(context));
      final listener = ImageStreamListener((info, _) {
        final w = info.image.width.toDouble();
        final h = info.image.height.toDouble();
        if (w > 0 && h > 0 && mounted) {
          setState(() => _rawAspect = w / h);
        }
      });
      stream.addListener(listener);
      _infoStream = stream;
      _infoListener = listener;
    }
  }

  @override
  void dispose() {
    if (_infoStream != null && _infoListener != null) {
      _infoStream!.removeListener(_infoListener!);
    }
    super.dispose();
  }

  void _resetAll() {
    setState(() {
      _rotateTurns = 0;
      _flipH = false;
      _straighten = 0.0;
      _crop = const Rect.fromLTWH(0, 0, 1, 1);
      _aspect = _AspectChoice.bebas;
      _preset = FilterPreset.asli;
      for (final k in _AdjustKey.values) {
        _adj[k] = 0.0;
      }
      _captions.clear();
      _masks.clear();
      _strokes.clear();
      _activeStroke = null;
      _activePointer = null;
      _strokeRev++;
      _blurStrength = 0.0;
      _blurCenter = const Offset(0.5, 0.5);
      _blurRadius = 0.30;
      _blurStrokes.clear();
      _activeBlurStroke = null;
      _activeBlurPointer = null;
      _blurRev++;
      _straightenOpen = false;
    });
  }

  void _rotate90() {
    HapticFeedback.selectionClick();
    setState(() {
      // Rotate CCW matching the reference icon (turns 3 == -90° / +270°).
      _rotateTurns = (_rotateTurns + 1) % 4;
      _crop = const Rect.fromLTWH(0, 0, 1, 1);
      if (_aspect != _AspectChoice.bebas) _applyAspect(_aspect);
    });
  }

  void _applyAspect(_AspectChoice choice) {
    setState(() {
      _aspect = choice;
      final target = choice.ratioFor(_geoAspect);
      if (target == null) return;
      final normRatio = target / _geoAspect; // normalized width / height
      double w = _crop.width;
      double h = _crop.height;
      if (w / h > normRatio) {
        w = h * normRatio;
      } else {
        h = w / normRatio;
      }
      w = w.clamp(0.15, 1.0);
      h = h.clamp(0.15, 1.0);
      final cx = _crop.center.dx.clamp(w / 2, 1.0 - w / 2);
      final cy = _crop.center.dy.clamp(h / 2, 1.0 - h / 2);
      _crop = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
    });
  }

  Future<bool> _confirmDiscard() async {
    if (!_isDirty || _saving) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text('Editan yang belum disimpan akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjut edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  final _captions = <EditorCaption>[];
  int _captionIndex = 0;
  double _pinchStartScale = 0.095;
  EditorCaption get _caption => _captions[_captionIndex];

  void _deleteCaption() {
    if (_captions.isEmpty) return;
    setState(() {
      _captions.removeAt(_captionIndex);
      if (_captionIndex >= _captions.length) {
        _captionIndex = math.max(0, _captions.length - 1);
      }
    });
  }

  Future<void> _enterText({bool edit = false}) async {
    var value = edit ? _caption.text : '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(edit ? 'Ubah teks' : 'Tambah teks'),
        content: TextFormField(
          initialValue: value,
          autofocus: true,
          maxLength: 160,
          maxLines: 3,
          onChanged: (v) => value = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (value.trim().isNotEmpty) Navigator.pop(ctx, value.trim());
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (edit) {
        _caption.text = result;
      } else {
        _captionIndex = _captions.length;
        _captions.add(EditorCaption(result));
      }
    });
  }

  Future<Uint8List> _renderText() =>
      renderCaptionsPng(_captions, _geoAspect * _crop.width / _crop.height);

  Future<void> _saveCopy() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = await widget.backend.saveEdited({
        'id': widget.item.id,
        if (_captions.isNotEmpty) 'lettering': await _renderText(),
        'masks': [for (final mask in _masks) mask.payload()],
        'matrix': _currentMatrix(),
        'cropLeft': _crop.left,
        'cropTop': _crop.top,
        'cropRight': _crop.right,
        'cropBottom': _crop.bottom,
        'rotateTurns': _rotateTurns,
        'straighten': _straighten,
        'flipH': _flipH,
        'vignette': _adj[_AdjustKey.vignette]!,
        'strokes': [for (final st in _strokes) st.toPayload()],
        if (_blurStrength > 0.02 &&
            (_blurMode != _BlurMode.brush || _blurStrokes.isNotEmpty)) ...{
          'blurMode': _blurMode.name,
          'blurStrength': _blurStrength,
          'blurX': _blurCenter.dx,
          'blurY': _blurCenter.dy,
          'blurRadius': _blurRadius,
          if (_blurMode == _BlurMode.brush)
            'blurStrokes': [for (final st in _blurStrokes) st.toPayload()],
        },
      });
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  String _hitTestCrop(Offset local, Rect imgRect) {
    final cropRect = Rect.fromLTRB(
      imgRect.left + _crop.left * imgRect.width,
      imgRect.top + _crop.top * imgRect.height,
      imgRect.left + _crop.right * imgRect.width,
      imgRect.top + _crop.bottom * imgRect.height,
    );
    const tol = 28.0;
    if ((local - cropRect.topLeft).distance <= tol) return 'tl';
    if ((local - cropRect.topRight).distance <= tol) return 'tr';
    if ((local - cropRect.bottomLeft).distance <= tol) return 'bl';
    if ((local - cropRect.bottomRight).distance <= tol) return 'br';
    if (cropRect.contains(local)) return 'move';
    return '';
  }

  void _updateCrop(Offset delta, Rect imgRect) {
    final dx = delta.dx / math.max(1.0, imgRect.width);
    final dy = delta.dy / math.max(1.0, imgRect.height);
    const minSize = 0.12;
    var l = _crop.left;
    var t = _crop.top;
    var r = _crop.right;
    var b = _crop.bottom;

    switch (_activeHandle) {
      case 'move':
        final w = r - l;
        final h = b - t;
        l = (l + dx).clamp(0.0, 1.0 - w);
        t = (t + dy).clamp(0.0, 1.0 - h);
        r = l + w;
        b = t + h;
      case 'tl':
        l = (l + dx).clamp(0.0, r - minSize);
        t = (t + dy).clamp(0.0, b - minSize);
      case 'tr':
        r = (r + dx).clamp(l + minSize, 1.0);
        t = (t + dy).clamp(0.0, b - minSize);
      case 'bl':
        l = (l + dx).clamp(0.0, r - minSize);
        b = (b + dy).clamp(t + minSize, 1.0);
      case 'br':
        r = (r + dx).clamp(l + minSize, 1.0);
        b = (b + dy).clamp(t + minSize, 1.0);
      default:
        return;
    }

    final lockedRatio = _aspect.ratioFor(_geoAspect);
    if (lockedRatio != null && _activeHandle != 'move') {
      final normRatio = lockedRatio / _geoAspect;
      var w = r - l;
      var h = w / normRatio;
      if (h > 1.0) {
        h = 1.0;
        w = h * normRatio;
      }
      if (h < minSize) {
        h = minSize;
        w = h * normRatio;
      }
      if (_activeHandle == 'tl') {
        l = (r - w).clamp(0.0, r - minSize);
        t = (b - h).clamp(0.0, b - minSize);
      } else if (_activeHandle == 'tr') {
        r = (l + w).clamp(l + minSize, 1.0);
        t = (b - h).clamp(0.0, b - minSize);
      } else if (_activeHandle == 'bl') {
        l = (r - w).clamp(0.0, r - minSize);
        b = (t + h).clamp(t + minSize, 1.0);
      } else if (_activeHandle == 'br') {
        r = (l + w).clamp(l + minSize, 1.0);
        b = (t + h).clamp(t + minSize, 1.0);
      }
    }

    setState(() => _crop = Rect.fromLTRB(l, t, r, b));
  }

  Rect _fitImageRect(Size box) {
    final availW = math.max(1.0, box.width - 28);
    final availH = math.max(1.0, box.height - 16);
    final ar = _geoAspect;
    double w = availW;
    double h = w / ar;
    if (h > availH) {
      h = availH;
      w = h * ar;
    }
    return Rect.fromCenter(
      center: Offset(box.width / 2, box.height / 2),
      width: w,
      height: h,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final matrix = _currentMatrix();
    final vignette = _adj[_AdjustKey.vignette]!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmDiscard()) nav.pop();
      },
      child: Scaffold(
        body: GlassBackdrop(
          child: SafeArea(
            child: Column(
              children: [
                _buildTopBar(scheme),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: _tab == _EditorTab.pangkas
                      ? _buildQuickTransformRow(scheme)
                      : const SizedBox.shrink(),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: LayoutBuilder(
                    builder: (context, constraints) {
                      final box = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      final imgRect = _fitImageRect(box);
                      final cropPx = Rect.fromLTRB(
                        imgRect.left + _crop.left * imgRect.width,
                        imgRect.top + _crop.top * imgRect.height,
                        imgRect.left + _crop.right * imgRect.width,
                        imgRect.top + _crop.bottom * imgRect.height,
                      );
                      final sScale = _straighten.abs() > 0.01
                          ? PhotoColorMatrix.straightenScale(
                              imgRect.width,
                              imgRect.height,
                              _straighten,
                            )
                          : 1.0;

                      Widget imageLayer = RepaintBoundary(
                        child: ColorFiltered(
                          colorFilter: ColorFilter.matrix(matrix),
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..rotateZ(_straighten * math.pi / 180.0)
                              ..scaleByDouble(sScale, sScale, 1.0, 1.0),
                            child: RotatedBox(
                              quarterTurns: _rotateTurns,
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..scaleByDouble(
                                    _flipH ? -1.0 : 1.0,
                                    1.0,
                                    1.0,
                                    1.0,
                                  ),
                                child: Image(
                                  image: GapixImageProvider(
                                    backend: widget.backend,
                                    id: widget.item.id,
                                    full: true,
                                    size: 1600,
                                  ),
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                  errorBuilder: (_, _, _) => Image(
                                    image: GapixImageProvider(
                                      backend: widget.backend,
                                      id: widget.item.id,
                                      size: 400,
                                    ),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );

                      Offset toNorm(Offset pos) => Offset(
                        ((pos.dx - cropPx.left) / math.max(1.0, cropPx.width))
                            .clamp(0.0, 1.0),
                        ((pos.dy - cropPx.top) / math.max(1.0, cropPx.height))
                            .clamp(0.0, 1.0),
                      );

                      final canvasStack = Stack(
                        children: [
                          Positioned.fromRect(
                            rect: imgRect,
                            child: ClipRect(child: imageLayer),
                          ),
                          for (final m in _masks)
                            Positioned.fromRect(
                              rect: imgRect,
                              child: ClipRect(
                                child: ShaderMask(
                                  blendMode: BlendMode.dstIn,
                                  shaderCallback: (bounds) => RadialGradient(
                                    center: Alignment(
                                      2 *
                                              (_crop.left +
                                                  m.center.dx * _crop.width) -
                                          1,
                                      2 *
                                              (_crop.top +
                                                  m.center.dy * _crop.height) -
                                          1,
                                    ),
                                    radius:
                                        m.radius *
                                        cropPx.shortestSide /
                                        imgRect.shortestSide,
                                    colors: const [
                                      Colors.white,
                                      Colors.white,
                                      Colors.transparent,
                                    ],
                                    stops: const [0, .55, 1],
                                  ).createShader(bounds),
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.matrix(m.matrix),
                                    child: imageLayer,
                                  ),
                                ),
                              ),
                            ),
                          if (_blurStrength > 0.02 &&
                              (_blurMode != _BlurMode.brush ||
                                  _blurStrokes.isNotEmpty))
                            Positioned.fromRect(
                              rect: imgRect,
                              child: IgnorePointer(
                                child: ClipRect(
                                  child: _blurMode == _BlurMode.full
                                      ? ImageFiltered(
                                          imageFilter: ui.ImageFilter.blur(
                                            sigmaX: _blurStrength * 14,
                                            sigmaY: _blurStrength * 14,
                                          ),
                                          child: imageLayer,
                                        )
                                      : _blurMode == _BlurMode.radial
                                      ? ShaderMask(
                                          blendMode: BlendMode.dstIn,
                                          shaderCallback: (bounds) =>
                                              RadialGradient(
                                                center: Alignment(
                                                  2 *
                                                          (_crop.left +
                                                              _blurCenter.dx *
                                                                  _crop.width) -
                                                      1,
                                                  2 *
                                                          (_crop.top +
                                                              _blurCenter.dy *
                                                                  _crop
                                                                      .height) -
                                                      1,
                                                ),
                                                radius:
                                                    _blurRadius *
                                                    1.45 *
                                                    cropPx.shortestSide /
                                                    imgRect.shortestSide,
                                                colors: const [
                                                  Colors.transparent,
                                                  Colors.transparent,
                                                  Colors.white,
                                                ],
                                                stops: const [0.0, 0.58, 1.0],
                                              ).createShader(bounds),
                                          child: ImageFiltered(
                                            imageFilter: ui.ImageFilter.blur(
                                              sigmaX: _blurStrength * 14,
                                              sigmaY: _blurStrength * 14,
                                            ),
                                            child: imageLayer,
                                          ),
                                        )
                                      : ImageFiltered(
                                          imageFilter: ui.ImageFilter.blur(
                                            sigmaX: _blurStrength * 14,
                                            sigmaY: _blurStrength * 14,
                                          ),
                                          child: const SizedBox.expand(),
                                        ),
                                ),
                              ),
                            ),
                          if (_tab == _EditorTab.buramkan &&
                              _blurMode == _BlurMode.radial)
                            Positioned.fromRect(
                              rect: Rect.fromCircle(
                                center: Offset(
                                  cropPx.left + _blurCenter.dx * cropPx.width,
                                  cropPx.top + _blurCenter.dy * cropPx.height,
                                ),
                                radius: _blurRadius * cropPx.shortestSide,
                              ),
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white70,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.center_focus_weak_rounded,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_blurMode == _BlurMode.brush &&
                              _blurStrokes.isNotEmpty)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _MarkupPainter(
                                    strokes: _blurStrokes,
                                    cropRect: cropPx,
                                    revision: _blurRev,
                                  ),
                                ),
                              ),
                            ),
                          if (vignette > 0.01)
                            Positioned.fromRect(
                              rect: cropPx,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      radius: 0.72,
                                      colors: [
                                        Colors.transparent,
                                        Colors.transparent,
                                        Color.fromRGBO(
                                          0,
                                          0,
                                          0,
                                          (vignette * 0.75).clamp(0.0, 0.85),
                                        ),
                                      ],
                                      stops: const [0.0, 0.45, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_tab == _EditorTab.mask && _masks.isNotEmpty)
                            Positioned.fromRect(
                              rect: Rect.fromCircle(
                                center: Offset(
                                  cropPx.left + _mask.center.dx * cropPx.width,
                                  cropPx.top + _mask.center.dy * cropPx.height,
                                ),
                                radius: _mask.radius * cropPx.shortestSide,
                              ),
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white70),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.control_point,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          // Markup layer spans the full canvas and maps points into cropPx.
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                size: Size.infinite,
                                painter: _MarkupPainter(
                                  strokes: _strokes,
                                  cropRect: cropPx,
                                  revision: _strokeRev,
                                ),
                              ),
                            ),
                          ),
                          if (_captions.isNotEmpty)
                            Positioned.fromRect(
                              rect: cropPx,
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: EditorCaptionPainter(
                                    _captions,
                                    selectedIndex: _tab == _EditorTab.text
                                        ? _captionIndex
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          if (_tab == _EditorTab.text && _captions.isNotEmpty)
                            CaptionDeleteBadge(
                              cropRect: cropPx,
                              caption: _caption,
                              onDelete: _deleteCaption,
                            ),
                          // Show cropped boundary cleanly on all tabs; show L-handles on Pangkas.
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                size: Size.infinite,
                                painter: _CropOverlayPainter(
                                  imageRect: imgRect,
                                  cropRect: cropPx,
                                  showGrid:
                                      _tab == _EditorTab.pangkas &&
                                      (_draggingCrop || _straightenOpen),
                                  showHandles: _tab == _EditorTab.pangkas,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );

                      if (_tab == _EditorTab.text) {
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onDoubleTap: () {
                            if (_captions.isNotEmpty) _enterText(edit: true);
                          },
                          onTapUp: (d) {
                            if (_captions.isNotEmpty) {
                              setState(
                                () => _caption.center = toNorm(d.localPosition),
                              );
                            }
                          },
                          onScaleStart: (_) {
                            if (_captions.isNotEmpty) {
                              _pinchStartScale = _caption.scale;
                            }
                          },
                          onScaleUpdate: (d) {
                            if (_captions.isEmpty) return;
                            setState(() {
                              if (d.pointerCount >= 2 &&
                                  (d.scale - 1.0).abs() > 0.005) {
                                _caption.scale = (_pinchStartScale * d.scale)
                                    .clamp(
                                      EditorCaption.minScale,
                                      EditorCaption.maxScale,
                                    );
                              }
                              final dx =
                                  d.focalPointDelta.dx /
                                  math.max(1.0, cropPx.width);
                              final dy =
                                  d.focalPointDelta.dy /
                                  math.max(1.0, cropPx.height);
                              _caption.center = Offset(
                                (_caption.center.dx + dx).clamp(0.0, 1.0),
                                (_caption.center.dy + dy).clamp(0.0, 1.0),
                              );
                            });
                          },
                          child: canvasStack,
                        );
                      }
                      if (_tab == _EditorTab.buramkan) {
                        if (_blurMode == _BlurMode.radial) {
                          void placeBlur(Offset pos) => setState(() {
                            _blurCenter = toNorm(pos);
                            if (_blurStrength < 0.05) _blurStrength = 0.45;
                          });
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (d) => placeBlur(d.localPosition),
                            onPanUpdate: (d) => placeBlur(d.localPosition),
                            child: canvasStack,
                          );
                        }
                        if (_blurMode == _BlurMode.brush) {
                          return Listener(
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: (e) {
                              if (_activeBlurPointer != null) return;
                              if (!cropPx.contains(e.localPosition)) return;
                              final stroke = _MarkupStroke(
                                color: Colors.white.withValues(alpha: 0.42).toARGB32(),
                                widthRatio: _blurBrushSize,
                                alpha: 0.42,
                                points: [toNorm(e.localPosition)],
                              );
                              setState(() {
                                if (_blurStrength < 0.05) _blurStrength = 0.55;
                                _activeBlurPointer = e.pointer;
                                _activeBlurStroke = stroke;
                                _blurStrokes.add(stroke);
                                _blurRev++;
                              });
                            },
                            onPointerMove: (e) {
                              if (e.pointer != _activeBlurPointer ||
                                  _activeBlurStroke == null) {
                                return;
                              }
                              final norm = toNorm(e.localPosition);
                              final pts = _activeBlurStroke!.points;
                              if (pts.isNotEmpty &&
                                  (norm - pts.last).distanceSquared < 0.00001) {
                                return;
                              }
                              setState(() {
                                pts.add(norm);
                                _blurRev++;
                              });
                            },
                            onPointerUp: (e) {
                              if (e.pointer != _activeBlurPointer) return;
                              setState(() {
                                _activeBlurPointer = null;
                                _activeBlurStroke = null;
                                _blurRev++;
                              });
                            },
                            onPointerCancel: (e) {
                              if (e.pointer != _activeBlurPointer) return;
                              setState(() {
                                _activeBlurPointer = null;
                                _activeBlurStroke = null;
                                _blurRev++;
                              });
                            },
                            child: canvasStack,
                          );
                        }
                      }
                      if (_tab == _EditorTab.mask) {
                        void place(Offset position) {
                          if (_masks.isNotEmpty) {
                            setState(() => _mask.center = toNorm(position));
                          }
                        }

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) => place(d.localPosition),
                          onPanUpdate: (d) => place(d.localPosition),
                          child: canvasStack,
                        );
                      }
                      if (_tab == _EditorTab.markup) {
                        return Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: (e) {
                            if (_activePointer != null) return;
                            if (!cropPx.contains(e.localPosition)) return;
                            final stroke = _MarkupStroke(
                              color: _brushColor.toARGB32(),
                              widthRatio: _highlighter
                                  ? _brushSize * 2.2
                                  : _brushSize,
                              alpha: _highlighter ? 0.42 : 1.0,
                              points: [toNorm(e.localPosition)],
                            );
                            setState(() {
                              _activePointer = e.pointer;
                              _activeStroke = stroke;
                              _strokes.add(stroke);
                              _strokeRev++;
                            });
                          },
                          onPointerMove: (e) {
                            if (e.pointer != _activePointer ||
                                _activeStroke == null) {
                              return;
                            }
                            final norm = toNorm(e.localPosition);
                            final pts = _activeStroke!.points;
                            if (pts.isNotEmpty &&
                                (norm - pts.last).distanceSquared < 0.000004) {
                              return;
                            }
                            setState(() {
                              pts.add(norm);
                              _strokeRev++;
                            });
                          },
                          onPointerUp: (e) {
                            if (e.pointer != _activePointer) return;
                            setState(() {
                              _activePointer = null;
                              _activeStroke = null;
                              _strokeRev++;
                            });
                          },
                          onPointerCancel: (e) {
                            if (e.pointer != _activePointer) return;
                            setState(() {
                              _activePointer = null;
                              _activeStroke = null;
                              _strokeRev++;
                            });
                          },
                          child: canvasStack,
                        );
                      }

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (d) {
                          if (_tab == _EditorTab.pangkas) {
                            final hit = _hitTestCrop(d.localPosition, imgRect);
                            if (hit.isNotEmpty) {
                              setState(() {
                                _activeHandle = hit;
                                _draggingCrop = true;
                              });
                            }
                          }
                        },
                        onPanUpdate: (d) {
                          if (_tab == _EditorTab.pangkas &&
                              _activeHandle != null) {
                            _updateCrop(d.delta, imgRect);
                          }
                        },
                        onPanEnd: (_) {
                          if (_tab == _EditorTab.pangkas) {
                            setState(() {
                              _activeHandle = null;
                              _draggingCrop = false;
                            });
                          }
                        },
                        child: canvasStack,
                      );
                    },
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: GlassPanel(
                    radius: 26,
                    fallback: scheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildSliderArea(scheme),
                          _buildToolStrip(scheme),
                          _buildCategoryBar(scheme),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Tutup',
            color: scheme.onSurface,
            onPressed: () async {
              final nav = Navigator.of(context);
              if (await _confirmDiscard()) nav.pop();
            },
            icon: const Icon(Icons.close_rounded, size: 26),
          ),
          Expanded(
            child: Text(
              'Edit Foto',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (_isDirty)
            FilledButton(
              onPressed: _saving ? null : _saveCopy,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: _saving
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: scheme.onPrimary,
                      ),
                    )
                  : const Text('Simpan salinan'),
            ),
          PopupMenuButton<String>(
            tooltip: 'Opsi lainnya',
            iconColor: scheme.onSurface,
            onSelected: (v) async {
              if (v == 'reset') {
                _resetAll();
              } else if (v == 'external') {
                await widget.backend.action('edit', [widget.item.id]);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'reset',
                child: ListTile(
                  leading: Icon(Icons.restart_alt_rounded),
                  title: Text('Setel ulang semua'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'external',
                child: ListTile(
                  leading: Icon(Icons.open_in_new_rounded),
                  title: Text('Edit dengan aplikasi lain…'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTransformRow(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
      child: Row(
        children: [
          _TonalIconPill(
            icon: Icons.straighten_rounded,
            tooltip: 'Luruskan',
            active: _straightenOpen || _straighten.abs() > 0.05,
            onTap: () => setState(() {
              _tab = _EditorTab.pangkas;
              _straightenOpen = !_straightenOpen;
            }),
          ),
          const Spacer(),
          PopupMenuButton<_AspectChoice>(
            tooltip: 'Rasio aspek',
            initialValue: _aspect,
            onSelected: _applyAspect,
            itemBuilder: (_) => [
              for (final c in _AspectChoice.values)
                PopupMenuItem(value: c, child: Text(c.label)),
            ],
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _aspect != _AspectChoice.bebas
                    ? scheme.secondaryContainer
                    : scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.crop_rounded,
                    color: _aspect != _AspectChoice.bebas
                        ? scheme.onSecondaryContainer
                        : scheme.onSurface,
                    size: 20,
                  ),
                  if (_aspect != _AspectChoice.bebas) ...[
                    const SizedBox(width: 6),
                    Text(
                      _aspect.label,
                      style: TextStyle(
                        color: scheme.onSecondaryContainer,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(width: 2),
                  Icon(
                    Icons.expand_more_rounded,
                    color: scheme.onSurfaceVariant,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _TonalIconPill(
            icon: Icons.flip_rounded,
            tooltip: 'Cermin horizontal',
            active: _flipH,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _flipH = !_flipH);
            },
          ),
          const SizedBox(width: 8),
          _TonalIconPill(
            icon: Icons.rotate_90_degrees_ccw_rounded,
            tooltip: 'Putar 90°',
            active: _rotateTurns != 0,
            onTap: _rotate90,
          ),
        ],
      ),
    );
  }

  Widget _buildSliderArea(ColorScheme scheme) {
    if (_tab == _EditorTab.text) {
      return const SizedBox.shrink();
    }
    if (_tab == _EditorTab.buramkan) {
      return _buildSlider(
        label: 'Buram',
        valueText: '${(_blurStrength * 100).round()}%',
        min: 0,
        max: 1,
        value: _blurStrength,
        accent: scheme.primary,
        onChanged: (v) => setState(() => _blurStrength = v),
        onReset: () => setState(() => _blurStrength = 0),
      );
    }
    if (_tab == _EditorTab.pangkas && _straightenOpen) {
      return _buildSlider(
        label: 'Luruskan',
        valueText:
            '${_straighten >= 0 ? "+" : ""}${_straighten.toStringAsFixed(1)}°',
        min: -45,
        max: 45,
        value: _straighten,
        accent: scheme.primary,
        onChanged: (v) => setState(() => _straighten = v),
        onReset: () => setState(() => _straighten = 0),
      );
    }
    if (_tab == _EditorTab.mask && _masks.isNotEmpty) {
      final radius = _parameter == 4;
      final value = radius ? _mask.radius : _mask.values[_parameter];
      void change(double v) => setState(() {
        if (radius) {
          _mask.radius = v;
        } else {
          _mask.values[_parameter] = v;
        }
      });
      return _buildSlider(
        label: _controls[_parameter],
        valueText: '${(value * 100).round()}',
        min: radius ? 0.05 : -1,
        max: 1,
        value: value,
        accent: scheme.primary,
        onChanged: change,
        onReset: () => change(radius ? 0.35 : 0),
      );
    }
    if (_tab == _EditorTab.sesuaikan) {
      final val = _adj[_adjustKey]!;
      return _buildSlider(
        label: _adjustKey.label,
        valueText: '${(val * 100).round()}',
        min: _adjustKey.min,
        max: 1.0,
        value: val,
        accent: scheme.primary,
        onChanged: (v) => setState(() => _adj[_adjustKey] = v),
        onReset: () => setState(() => _adj[_adjustKey] = 0),
      );
    }
    if (_tab == _EditorTab.markup) {
      return _buildSlider(
        label: _highlighter ? 'Ukuran stabilo' : 'Ukuran pena',
        valueText: '${(_brushSize * 1000).round()}',
        min: 0.005,
        max: 0.04,
        value: _brushSize,
        accent: _brushColor == Colors.black ? scheme.primary : _brushColor,
        onChanged: (v) => setState(() => _brushSize = v),
        onReset: null,
      );
    }
    return const SizedBox(height: 12);
  }

  Widget _buildSlider({
    required String label,
    required String valueText,
    required double min,
    required double max,
    required double value,
    required Color accent,
    required ValueChanged<double> onChanged,
    VoidCallback? onReset,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Row(
        children: [
          Container(
            width: 52,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              valueText,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 12,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: accent,
                thumbColor: accent,
                inactiveTrackColor: scheme.surfaceContainerHighest,
                trackHeight: 6,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              ),
              child: Slider(
                min: min,
                max: max,
                value: value.clamp(min, max),
                onChanged: onChanged,
              ),
            ),
          ),
          if (onReset != null)
            IconButton(
              tooltip: 'Reset $label',
              color: scheme.onSurfaceVariant,
              iconSize: 20,
              onPressed: onReset,
              icon: const Icon(Icons.replay_rounded),
            ),
        ],
      ),
    );
  }

  Widget _buildToolStrip(ColorScheme scheme) {
    final children = <Widget>[];
    switch (_tab) {
      case _EditorTab.text:
        return EditorTextToolbar(
          captions: _captions,
          selectedIndex: _captionIndex,
          onSelectIndex: (i) => setState(() => _captionIndex = i),
          onAddText: () => _enterText(),
          onEditText: () => _enterText(edit: true),
          onDeleteText: _deleteCaption,
          onChanged: () => setState(() {}),
        );
      case _EditorTab.pangkas:
        for (final c in _AspectChoice.values) {
          children.add(
            _ToolTile(
              label: c.label,
              icon: Icons.crop_rounded,
              active: _aspect == c,
              onTap: () => _applyAspect(c),
            ),
          );
        }
      case _EditorTab.sesuaikan:
        for (final k in _AdjustKey.values) {
          final active = _adjustKey == k;
          final modified = _adj[k]!.abs() > 0.005;
          children.add(
            _ToolTile(
              label: k.label,
              icon: k.icon,
              active: active,
              dot: modified,
              onTap: () => setState(() => _adjustKey = k),
            ),
          );
        }
      case _EditorTab.buramkan:
        children.add(
          _ToolTile(
            label: 'Seluruh foto',
            icon: Icons.blur_on_rounded,
            active: _blurMode == _BlurMode.full,
            onTap: () => setState(() {
              _blurMode = _BlurMode.full;
              if (_blurStrength < 0.05) _blurStrength = 0.45;
            }),
          ),
        );
        children.add(
          _ToolTile(
            label: 'Fokus radial',
            icon: Icons.blur_circular_rounded,
            active: _blurMode == _BlurMode.radial,
            onTap: () => setState(() {
              _blurMode = _BlurMode.radial;
              if (_blurStrength < 0.05) _blurStrength = 0.45;
            }),
          ),
        );
        children.add(
          _ToolTile(
            label: 'Kuas buram',
            icon: Icons.brush_rounded,
            active: _blurMode == _BlurMode.brush,
            onTap: () => setState(() => _blurMode = _BlurMode.brush),
          ),
        );
        if (_blurMode == _BlurMode.radial) {
          children.add(
            _ToolTile(
              label: 'Fokus kecil',
              icon: Icons.remove_circle_outline_rounded,
              active: false,
              onTap: () => setState(
                () => _blurRadius = (_blurRadius - 0.06).clamp(0.10, 0.70),
              ),
            ),
          );
          children.add(
            _ToolTile(
              label: 'Fokus besar',
              icon: Icons.add_circle_outline_rounded,
              active: false,
              onTap: () => setState(
                () => _blurRadius = (_blurRadius + 0.06).clamp(0.10, 0.70),
              ),
            ),
          );
        }
        if (_blurMode == _BlurMode.brush) {
          children.add(
            _ToolTile(
              label: 'Urung',
              icon: Icons.undo_rounded,
              active: false,
              onTap: _blurStrokes.isEmpty
                  ? () {}
                  : () => setState(() {
                      _blurStrokes.removeLast();
                      _blurRev++;
                    }),
            ),
          );
          children.add(
            _ToolTile(
              label: 'Hapus',
              icon: Icons.delete_sweep_outlined,
              active: false,
              onTap: _blurStrokes.isEmpty
                  ? () {}
                  : () => setState(() {
                      _blurStrokes.clear();
                      _blurRev++;
                    }),
            ),
          );
        }
      case _EditorTab.mask:
        if (_masks.length < 6) {
          children.add(
            _ToolTile(
              label: 'Tambah',
              icon: Icons.add,
              active: false,
              onTap: () => setState(_addMask),
            ),
          );
        }
        if (_masks.isNotEmpty) {
          children.add(
            _ToolTile(
              label: 'Mask ${_selected + 1}/${_masks.length}',
              icon: Icons.layers_outlined,
              active: true,
              onTap: () =>
                  setState(() => _selected = (_selected + 1) % _masks.length),
            ),
          );
          for (var i = 0; i < _controls.length; i++) {
            children.add(
              _ToolTile(
                label: _controls[i],
                icon: i == 4
                    ? Icons.radio_button_unchecked
                    : _AdjustKey.values[i].icon,
                active: _parameter == i,
                onTap: () => setState(() => _parameter = i),
              ),
            );
          }
          children.add(
            _ToolTile(
              label: 'Hapus',
              icon: Icons.delete_outline,
              active: false,
              onTap: () => setState(() {
                _masks.removeAt(_selected);
                _selected = 0;
              }),
            ),
          );
        }
      case _EditorTab.filter:
        for (final p in FilterPreset.values) {
          children.add(
            _ToolTile(
              label: p.label,
              icon: Icons.auto_awesome_outlined,
              active: _preset == p,
              onTap: () => setState(() => _preset = p),
            ),
          );
        }
      case _EditorTab.markup:
        children.add(
          _ToolTile(
            label: 'Pena',
            icon: Icons.edit_rounded,
            active: !_highlighter,
            onTap: () => setState(() => _highlighter = false),
          ),
        );
        children.add(
          _ToolTile(
            label: 'Stabilo',
            icon: Icons.highlight_rounded,
            active: _highlighter,
            onTap: () => setState(() => _highlighter = true),
          ),
        );
        for (final col in _swatches) {
          final selected = _brushColor.toARGB32() == col.toARGB32();
          final darkSwatch = col.computeLuminance() < 0.35;
          children.add(
            Padding(
              padding: const EdgeInsets.only(right: 10, top: 20),
              child: GestureDetector(
                onTap: () => setState(() => _brushColor = col),
                child: AnimatedScale(
                  scale: selected ? 1.14 : 1.0,
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: col,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: scheme.primary.withValues(alpha: 0.45),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: selected
                        ? Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: darkSwatch ? Colors.white : Colors.black,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          );
        }
        children.add(
          _ToolTile(
            label: 'Urung',
            icon: Icons.undo_rounded,
            active: false,
            onTap: _strokes.isEmpty
                ? () {}
                : () => setState(() {
                    _strokes.removeLast();
                    _strokeRev++;
                  }),
          ),
        );
        children.add(
          _ToolTile(
            label: 'Hapus',
            icon: Icons.delete_sweep_outlined,
            active: false,
            onTap: _strokes.isEmpty
                ? () {}
                : () => setState(() {
                    _strokes.clear();
                    _strokeRev++;
                  }),
          ),
        );
    }

    return SizedBox(
      height: 86,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        children: children,
      ),
    );
  }

  Widget _buildCategoryBar(ColorScheme scheme) {
    Widget tabPill(_EditorTab tab, String label) {
      final selected = _tab == tab;
      return InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => setState(() {
          if (tab == _EditorTab.mask && _masks.isEmpty) _addMask();
          _tab = tab;
          if (tab != _EditorTab.pangkas) _straightenOpen = false;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: selected ? scheme.primary : Colors.transparent,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13.5,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            tabPill(_EditorTab.pangkas, 'Pangkas'),
            tabPill(_EditorTab.sesuaikan, 'Sesuaikan'),
            tabPill(_EditorTab.filter, 'Filter'),
            tabPill(_EditorTab.buramkan, 'Buramkan'),
            tabPill(_EditorTab.mask, 'Mask'),
            tabPill(_EditorTab.markup, 'Markup'),
            tabPill(_EditorTab.text, 'Teks'),
          ],
        ),
      ),
    );
  }
}

class _TonalIconPill extends StatelessWidget {
  const _TonalIconPill({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 40,
          decoration: BoxDecoration(
            color: active
                ? scheme.secondaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            icon,
            color: active ? scheme.onSecondaryContainer : scheme.onSurface,
            size: 21,
          ),
        ),
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.dot = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool dot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 78,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: 78,
                height: 46,
                decoration: BoxDecoration(
                  color: active
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(active ? 22 : 14),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      icon,
                      color: active
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      size: 22,
                    ),
                    if (dot)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropOverlayPainter extends CustomPainter {
  _CropOverlayPainter({
    required this.imageRect,
    required this.cropRect,
    required this.showGrid,
    this.showHandles = true,
  });

  final Rect imageRect;
  final Rect cropRect;
  final bool showGrid;
  final bool showHandles;

  @override
  void paint(Canvas canvas, Size size) {
    // Dim outside crop area (solid black mask when not actively cropping).
    final outer = Path()
      ..addRect(Offset.zero & size)
      ..addRect(cropRect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      outer,
      Paint()
        ..color = showHandles
            ? const Color(0x99000000)
            : const Color(0xF0000000),
    );

    if (!showHandles) return;

    // Thin border around crop.
    canvas.drawRect(
      cropRect,
      Paint()
        ..color = Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    if (showGrid) {
      final gp = Paint()
        ..color = Colors.white38
        ..strokeWidth = 0.8;
      for (var i = 1; i <= 2; i++) {
        final x = cropRect.left + cropRect.width * i / 3;
        final y = cropRect.top + cropRect.height * i / 3;
        canvas.drawLine(
          Offset(x, cropRect.top),
          Offset(x, cropRect.bottom),
          gp,
        );
        canvas.drawLine(
          Offset(cropRect.left, y),
          Offset(cropRect.right, y),
          gp,
        );
      }
    }

    // Thick white L-shaped corner handles matching Google Photos.
    final hp = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;
    const arm = 22.0;

    // Top-left
    canvas.drawLine(
      cropRect.topLeft,
      cropRect.topLeft + const Offset(arm, 0),
      hp,
    );
    canvas.drawLine(
      cropRect.topLeft,
      cropRect.topLeft + const Offset(0, arm),
      hp,
    );
    // Top-right
    canvas.drawLine(
      cropRect.topRight,
      cropRect.topRight + const Offset(-arm, 0),
      hp,
    );
    canvas.drawLine(
      cropRect.topRight,
      cropRect.topRight + const Offset(0, arm),
      hp,
    );
    // Bottom-left
    canvas.drawLine(
      cropRect.bottomLeft,
      cropRect.bottomLeft + const Offset(arm, 0),
      hp,
    );
    canvas.drawLine(
      cropRect.bottomLeft,
      cropRect.bottomLeft + const Offset(0, -arm),
      hp,
    );
    // Bottom-right
    canvas.drawLine(
      cropRect.bottomRight,
      cropRect.bottomRight + const Offset(-arm, 0),
      hp,
    );
    canvas.drawLine(
      cropRect.bottomRight,
      cropRect.bottomRight + const Offset(0, -arm),
      hp,
    );
  }

  @override
  bool shouldRepaint(_CropOverlayPainter old) =>
      old.cropRect != cropRect ||
      old.imageRect != imageRect ||
      old.showGrid != showGrid ||
      old.showHandles != showHandles;
}

class _MarkupPainter extends CustomPainter {
  _MarkupPainter({
    required this.strokes,
    required this.cropRect,
    required this.revision,
  });

  final List<_MarkupStroke> strokes;
  final Rect cropRect;
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    if (strokes.isEmpty || cropRect.isEmpty) return;
    canvas.save();
    canvas.clipRect(cropRect);
    final minSide = math.min(cropRect.width, cropRect.height);

    for (final st in strokes) {
      if (st.points.isEmpty) continue;
      final strokeW = math.max(2.5, st.widthRatio * minSide);
      final paint = Paint()
        ..color = Color(st.color).withValues(alpha: st.alpha)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = strokeW;

      if (st.points.length == 1) {
        final px = cropRect.left + st.points.first.dx * cropRect.width;
        final py = cropRect.top + st.points.first.dy * cropRect.height;
        canvas.drawCircle(
          Offset(px, py),
          strokeW / 2,
          Paint()
            ..color = Color(st.color).withValues(alpha: st.alpha)
            ..style = PaintingStyle.fill,
        );
        continue;
      }

      final path = Path();
      Offset pt(int i) => Offset(
        cropRect.left + st.points[i].dx * cropRect.width,
        cropRect.top + st.points[i].dy * cropRect.height,
      );
      final first = pt(0);
      path.moveTo(first.dx, first.dy);
      for (var i = 1; i < st.points.length - 1; i++) {
        final curr = pt(i);
        final next = pt(i + 1);
        final mid = Offset((curr.dx + next.dx) / 2, (curr.dy + next.dy) / 2);
        path.quadraticBezierTo(curr.dx, curr.dy, mid.dx, mid.dy);
      }
      final last = pt(st.points.length - 1);
      path.lineTo(last.dx, last.dy);
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkupPainter old) =>
      old.revision != revision || old.cropRect != cropRect;
}
