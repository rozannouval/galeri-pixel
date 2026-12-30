import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../utils/color_matrix.dart';
import 'editor_text_layer.dart';
import 'glass.dart';

class VideoEditorScreen extends StatefulWidget {
  const VideoEditorScreen({
    super.key,
    required this.item,
    required this.backend,
  });
  final MediaItem item;
  final GalleryBackend backend;
  @override
  State<VideoEditorScreen> createState() => _VideoEditorScreenState();
}

RangeValues fitMusic(RangeValues selection, double limit) {
  return RangeValues(
    selection.start,
    math.min(selection.start + limit, selection.end),
  );
}

enum _VideoTab { potong, pangkas, sesuaikan, filter, teks, audio }

enum _VideoAdjustKey {
  kecerahan,
  kontras,
  saturasi,
  suhu,
  tint,
  sorotan,
  bayangan,
  vignette,
}

extension _VideoAdjustMeta on _VideoAdjustKey {
  String get label => switch (this) {
    _VideoAdjustKey.kecerahan => 'Kecerahan',
    _VideoAdjustKey.kontras => 'Kontras',
    _VideoAdjustKey.saturasi => 'Saturasi',
    _VideoAdjustKey.suhu => 'Suhu',
    _VideoAdjustKey.tint => 'Tint',
    _VideoAdjustKey.sorotan => 'Sorotan',
    _VideoAdjustKey.bayangan => 'Bayangan',
    _VideoAdjustKey.vignette => 'Vignette',
  };

  IconData get icon => switch (this) {
    _VideoAdjustKey.kecerahan => Icons.brightness_6_outlined,
    _VideoAdjustKey.kontras => Icons.contrast_rounded,
    _VideoAdjustKey.saturasi => Icons.palette_outlined,
    _VideoAdjustKey.suhu => Icons.thermostat_rounded,
    _VideoAdjustKey.tint => Icons.colorize_rounded,
    _VideoAdjustKey.sorotan => Icons.wb_sunny_outlined,
    _VideoAdjustKey.bayangan => Icons.brightness_low_outlined,
    _VideoAdjustKey.vignette => Icons.vignette_outlined,
  };

  double get min => this == _VideoAdjustKey.vignette ? 0.0 : -1.0;
}

enum _VideoAspect { bebas, asli, r1x1, r4x5, r9x16, r16x9 }

extension _VideoAspectMeta on _VideoAspect {
  String get label => switch (this) {
    _VideoAspect.bebas => 'Bebas',
    _VideoAspect.asli => 'Asli',
    _VideoAspect.r1x1 => '1:1',
    _VideoAspect.r4x5 => '4:5',
    _VideoAspect.r9x16 => '9:16',
    _VideoAspect.r16x9 => '16:9',
  };

  double? ratioFor(double geoAspect) => switch (this) {
    _VideoAspect.bebas => null,
    _VideoAspect.asli => geoAspect,
    _VideoAspect.r1x1 => 1.0,
    _VideoAspect.r4x5 => 4.0 / 5.0,
    _VideoAspect.r9x16 => 9.0 / 16.0,
    _VideoAspect.r16x9 => 16.0 / 9.0,
  };
}

class _VideoEditorScreenState extends State<VideoEditorScreen>
    with WidgetsBindingObserver {
  late final player = VideoPlayerController.contentUri(
    Uri.parse(widget.item.uri),
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );
  VideoPlayerController? music;

  RangeValues? trim, cut, track;
  String? uri;
  _VideoTab _tab = _VideoTab.potong;
  _VideoAdjustKey _adjustKey = _VideoAdjustKey.kecerahan;
  final Map<_VideoAdjustKey, double> _adj = {
    for (final k in _VideoAdjustKey.values) k: 0.0,
  };
  FilterPreset preset = FilterPreset.asli;

  // Crop / Transform state
  Rect _crop = const Rect.fromLTRB(0, 0, 1, 1);
  _VideoAspect _aspect = _VideoAspect.bebas;
  int _rotateTurns = 0;
  double _straighten = 0;
  bool _flipH = false;
  String? _activeHandle;
  bool _draggingCrop = false;

  // Text overlay state
  final List<EditorCaption> _captions = [];
  int _captionIndex = 0;
  double _pinchStartScale = 0.095;
  EditorCaption get _caption => _captions[_captionIndex];

  // Audio state
  double volume = 100, songVolume = 35;
  double _lastNonZeroVolume = 100;
  bool _muted = false;

  bool saving = false, failed = false, seeking = false, picking = false;
  int generation = 0;

  double get total => player.value.duration.inMilliseconds.toDouble();
  double get removed => cut == null ? 0 : cut!.end - cut!.start;
  double get duration => trim == null ? 0 : trim!.end - trim!.start - removed;

  double get _rawAspect {
    final ar = player.value.aspectRatio;
    return ar.isFinite && ar > 0 ? ar : 16 / 9;
  }

  double get _geoAspect => _rotateTurns.isOdd ? 1.0 / _rawAspect : _rawAspect;

  List<double> get matrix {
    var m = PhotoColorMatrix.compose(
      brightness: _adj[_VideoAdjustKey.kecerahan]!,
      contrast: _adj[_VideoAdjustKey.kontras]!,
      saturation: _adj[_VideoAdjustKey.saturasi]!,
      warmth: _adj[_VideoAdjustKey.suhu]!,
      highlights: _adj[_VideoAdjustKey.sorotan]!,
      shadows: _adj[_VideoAdjustKey.bayangan]!,
      preset: preset,
    );
    final tint = _adj[_VideoAdjustKey.tint]!;
    if (tint.abs() > 0.001) {
      final t = tint * 24.0;
      m = PhotoColorMatrix.multiply(<double>[
        1 + tint * 0.04, 0, 0, 0, t * 0.5, //
        0, 1 - tint * 0.04, 0, 0, -t, //
        0, 0, 1 + tint * 0.04, 0, t * 0.5, //
        0, 0, 0, 1, 0, //
      ], m);
    }
    return m;
  }

  bool get _isDirty {
    final r = trim;
    if (r == null) return false;
    final cropChanged =
        _crop.left > 0.002 ||
        _crop.top > 0.002 ||
        _crop.right < 0.998 ||
        _crop.bottom < 0.998;
    return r.start > 0 ||
        r.end < total ||
        cut != null ||
        volume != 100 ||
        music != null ||
        preset != FilterPreset.asli ||
        _adj.values.any((v) => v.abs() > 0.005) ||
        cropChanged ||
        _rotateTurns != 0 ||
        _straighten.abs() > 0.05 ||
        _flipH ||
        _captions.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initPlayer();
  }

  Future<void> initPlayer() async {
    try {
      await player.initialize();
      if (!mounted) return;
      if (total < 1) throw StateError('Durasi tidak tersedia');
      setState(() => trim = RangeValues(0, total));
      player.addListener(tick);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      pause();
    }
  }

  @override
  void dispose() {
    generation++;
    WidgetsBinding.instance.removeObserver(this);
    player.removeListener(tick);
    player.dispose();
    music?.dispose();
    super.dispose();
  }

  void pause() {
    generation++;
    player.pause();
    music?.pause();
  }

  void tick() {
    if (seeking || !mounted || trim == null) return;
    final pos = player.value.position.inMilliseconds;
    if (!player.value.isPlaying) {
      if (music?.value.isPlaying == true) music?.pause();
      return;
    }
    if (pos >= trim!.end) {
      pause();
      return;
    }
    if (cut != null && pos >= cut!.start && pos < cut!.end) {
      skip();
      return;
    }
    if (track != null &&
        music!.value.isPlaying &&
        pos - trim!.start - (cut != null && pos >= cut!.end ? removed : 0) >=
            track!.end - track!.start) {
      music!.pause();
    }
  }

  Future<void> skip() async {
    seeking = true;
    final version = generation;
    try {
      await music?.pause();
      await player.seekTo(ms(cut!.end));
      if (mounted &&
          version == generation &&
          track != null &&
          cut!.start - trim!.start < track!.end - track!.start) {
        await music!.seekTo(ms(track!.start + cut!.start - trim!.start));
        if (mounted && version == generation) await music!.play();
      }
    } finally {
      seeking = false;
    }
  }

  Duration ms(double v) => Duration(milliseconds: v.round().clamp(0, 86400000));

  String clock(double v) {
    final s = (v / 1000).floor().clamp(0, 35999);
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final rem = (s % 60).toString().padLeft(2, '0');
    return '$m.$rem';
  }

  String time(double v) =>
      '${ms(v).toString().split('.').first}.${v.round() % 1000 ~/ 100}';

  Future<void> play() async {
    if (trim == null) return;
    if (player.value.isPlaying) {
      pause();
      return;
    }
    final version = ++generation;
    final cur = player.value.position.inMilliseconds.toDouble();
    final restart = cur < trim!.start || cur >= trim!.end - 150;
    if (restart) {
      await player.seekTo(ms(trim!.start));
    }
    if (!mounted || version != generation) return;
    if (track != null) {
      final offset = math.max(0.0, player.value.position.inMilliseconds - trim!.start);
      await music!.seekTo(ms(track!.start + offset));
    }
    if (!mounted || version != generation) return;
    await Future.wait([player.play(), if (music != null) music!.play()]);
  }

  void toggleMute() {
    setState(() {
      if (_muted || volume <= 0.1) {
        _muted = false;
        volume = _lastNonZeroVolume > 0 ? _lastNonZeroVolume : 100;
      } else {
        _lastNonZeroVolume = volume;
        _muted = true;
        volume = 0;
      }
    });
    updateGain();
  }

  void updateGain() {
    final peak = math.max(
      100.0,
      math.max(volume, music == null ? 0.0 : songVolume),
    );
    player.setVolume(volume / peak);
    music?.setVolume(songVolume / peak);
  }

  Future<void> pickMusic() async {
    if (picking) return;
    pause();
    setState(() => picking = true);
    VideoPlayerController? next;
    try {
      final path = await const MethodChannel(
        'id.localgallery.lan/gallery',
      ).invokeMethod<String>('pickMusic');
      if (!mounted || path == null) return;
      next = VideoPlayerController.contentUri(
        Uri.parse(path),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      await next.initialize();
      final length = next.value.duration.inMilliseconds.toDouble();
      if (length < 1) throw StateError('Durasi tidak tersedia');
      if (!mounted) return;
      music?.dispose();
      setState(() {
        music = next;
        uri = path;
        track = RangeValues(0, math.min(length, duration));
      });
      next = null;
      updateGain();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Audio tidak dapat dibuka. Coba MP3 atau M4A lokal.'),
          ),
        );
      }
    } finally {
      await next?.dispose();
      if (mounted) setState(() => picking = false);
    }
  }

  Future<bool> _confirmDiscard() async {
    if (!_isDirty || saving) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text('Editan video yang belum disimpan akan hilang.'),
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
    pause();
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

  Future<void> save() async {
    pause();
    setState(() => saving = true);
    try {
      Uint8List? lettering;
      if (_captions.isNotEmpty) {
        final cropAspect = _geoAspect * _crop.width / _crop.height;
        lettering = await renderCaptionsPng(_captions, cropAspect);
      }
      final result = await widget.backend.saveEdited({
        'id': widget.item.id,
        'startMs': trim!.start.round(),
        'endMs': trim!.end.round(),
        if (cut != null) ...{
          'cutStartMs': cut!.start.round(),
          'cutEndMs': cut!.end.round(),
        },
        'volume': volume,
        'musicVolume': songVolume,
        if (track != null) ...{
          'musicUri': uri,
          'musicStartMs': track!.start.round(),
          'musicEndMs': track!.end.round(),
        },
        'matrix': matrix,
        'cropLeft': _crop.left,
        'cropTop': _crop.top,
        'cropRight': _crop.right,
        'cropBottom': _crop.bottom,
        'rotateTurns': _rotateTurns,
        'straighten': _straighten,
        'flipH': _flipH,
        'vignette': _adj[_VideoAdjustKey.vignette]!,
        'lettering': ?lettering,
      });
      if (mounted) Navigator.pop(context, result);
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan video. $e')));
      }
    }
  }

  // ---------- Crop math ----------
  void _applyAspect(_VideoAspect choice) {
    setState(() {
      _aspect = choice;
      final target = choice.ratioFor(_geoAspect);
      if (target == null) return;
      final normRatio = target / _geoAspect;
      double w = 1.0;
      double h = w / normRatio;
      if (h > 1.0) {
        h = 1.0;
        w = h * normRatio;
      }
      _crop = Rect.fromCenter(
        center: const Offset(0.5, 0.5),
        width: w.clamp(0.15, 1.0),
        height: h.clamp(0.15, 1.0),
      );
    });
  }

  Rect _fitVideoRect(Size box) {
    final availW = math.max(1.0, box.width - 20);
    final availH = math.max(1.0, box.height - 64);
    final ar = _geoAspect;
    double w = availW;
    double h = w / ar;
    if (h > availH) {
      h = availH;
      w = h * ar;
    }
    return Rect.fromCenter(
      center: Offset(box.width / 2, (box.height - 56) / 2),
      width: w,
      height: h,
    );
  }

  String _hitTestCrop(Offset local, Rect vidRect) {
    final cropRect = Rect.fromLTRB(
      vidRect.left + _crop.left * vidRect.width,
      vidRect.top + _crop.top * vidRect.height,
      vidRect.left + _crop.right * vidRect.width,
      vidRect.top + _crop.bottom * vidRect.height,
    );
    const tol = 30.0;
    if ((local - cropRect.topLeft).distance <= tol) return 'tl';
    if ((local - cropRect.topRight).distance <= tol) return 'tr';
    if ((local - cropRect.bottomLeft).distance <= tol) return 'bl';
    if ((local - cropRect.bottomRight).distance <= tol) return 'br';
    if (cropRect.contains(local)) return 'move';
    return '';
  }

  void _updateCrop(Offset delta, Rect vidRect) {
    final dx = delta.dx / math.max(1.0, vidRect.width);
    final dy = delta.dy / math.max(1.0, vidRect.height);
    const minSize = 0.14;
    var l = _crop.left, t = _crop.top, r = _crop.right, b = _crop.bottom;

    switch (_activeHandle) {
      case 'move':
        final w = r - l, h = b - t;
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

  Future<void> enterRange(
    String title,
    RangeValues current,
    double min,
    double max,
    ValueChanged<RangeValues> change, {
    required bool audio,
  }) async {
    pause();
    final form = GlobalKey<FormState>();
    String start = (current.start / 1000).toStringAsFixed(3),
        end = (current.end / 1000).toStringAsFixed(3);
    double parse(String value) =>
        ((double.tryParse(value.replaceAll(',', '.')) ?? -1) * 1000)
            .roundToDouble();
    final result = await showDialog<RangeValues>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: start,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Mulai (detik)'),
                  onChanged: (v) => start = v,
                  validator: (_) => parse(start) >= min && parse(start) < max
                      ? null
                      : 'Periksa waktu mulai',
                ),
                TextFormField(
                  initialValue: end,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Selesai (detik)',
                  ),
                  onChanged: (v) => end = v,
                  validator: (_) {
                    final a = parse(start), b = parse(end);
                    if (b <= a || b > max) {
                      return 'Akhir harus setelah awal dan dalam durasi';
                    }
                    if (audio && b - a > duration) {
                      return 'Maksimal ${(duration / 1000).toStringAsFixed(2)} detik';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(ctx, RangeValues(parse(start), parse(end)));
              }
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (audio) {
        track = result;
      } else {
        change(result);
      }
      if (track != null) track = fitMusic(track!, duration);
    });
    if (!audio) await player.seekTo(ms(result.start));
  }

  Widget _buildTopBar() {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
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
              'Edit Video',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          FilledButton(
            onPressed: _isDirty && !saving && !picking ? save : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            child: saving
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
        ],
      ),
    );
  }

  Widget _buildPlaybackOverlay() {
    return ValueListenableBuilder(
      valueListenable: player,
      builder: (_, val, _) {
        final double pos = val.position.inMilliseconds
            .toDouble()
            .clamp(0.0, math.max(1.0, total))
            .toDouble();
        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: val.isPlaying ? 'Jeda' : 'Putar',
                    visualDensity: VisualDensity.compact,
                    onPressed: play,
                    icon: Icon(
                      val.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${clock(pos)} / ${clock(total)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _muted || volume <= 0.1 ? 'Nyalakan suara' : 'Bisukan',
                    visualDensity: VisualDensity.compact,
                    onPressed: toggleMute,
                    icon: Icon(
                      _muted || volume <= 0.1
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 22,
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2.5,
                    activeTrackColor: Colors.white,
                    inactiveTrackColor: Colors.white30,
                    thumbColor: Colors.white,
                    overlayColor: Colors.white24,
                    thumbShape: const _BarThumbShape(),
                  ),
                  child: Slider(
                    min: 0,
                    max: math.max(1.0, total),
                    value: pos,
                    onChanged: (v) {
                      pause();
                      player.seekTo(ms(v));
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrimControls() {
    final scheme = Theme.of(context).colorScheme;
    final r = trim!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => enterRange(
                  'Pangkas',
                  r,
                  0,
                  total,
                  (v) {
                    trim = v;
                    cut = null;
                  },
                  audio: false,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 15,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${time(r.start)} – ${time(r.end)}',
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Hasil ${time(duration)}',
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: scheme.primary,
              inactiveTrackColor: scheme.surfaceContainerHighest,
              thumbColor: scheme.primary,
              trackHeight: 5,
            ),
            child: RangeSlider(
              values: r,
              min: 0,
              max: total,
              onChanged: (v) {
                if (v.end.round() <= v.start.round()) return;
                pause();
                setState(() {
                  trim = v;
                  cut = null;
                  if (track != null) track = fitMusic(track!, duration);
                });
              },
              onChangeEnd: (v) => player.seekTo(ms(v.start)),
            ),
          ),
          if (r.end - r.start > 300)
            Row(
              children: [
                Icon(
                  Icons.content_cut_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Buang bagian tengah',
                    style: TextStyle(color: scheme.onSurface, fontSize: 13),
                  ),
                ),
                Switch(
                  value: cut != null,
                  onChanged: (on) {
                    pause();
                    setState(() {
                      final third = (r.end - r.start) / 3;
                      cut = on
                          ? RangeValues(r.start + third, r.end - third)
                          : null;
                      if (track != null) track = fitMusic(track!, duration);
                    });
                  },
                ),
              ],
            ),
          if (cut != null)
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: scheme.error,
                inactiveTrackColor: scheme.surfaceContainerHighest,
                thumbColor: scheme.error,
                trackHeight: 4,
              ),
              child: RangeSlider(
                values: cut!,
                min: r.start + 1,
                max: r.end - 1,
                onChanged: (v) {
                  if (v.end.round() <= v.start.round()) return;
                  pause();
                  setState(() {
                    cut = v;
                    if (track != null) track = fitMusic(track!, duration);
                  });
                },
                onChangeEnd: (v) => player.seekTo(ms(v.start)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCropControls() {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${_straighten.round()}°',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _RoundTransformBtn(
                label: 'Cerminkan',
                icon: Icons.flip_rounded,
                active: _flipH,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _flipH = !_flipH);
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StraightenRuler(
                  angle: _straighten,
                  onChanged: (v) => setState(() => _straighten = v),
                ),
              ),
              const SizedBox(width: 8),
              _RoundTransformBtn(
                label: 'Putar',
                icon: Icons.rotate_90_degrees_ccw_rounded,
                active: _rotateTurns != 0,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _rotateTurns = (_rotateTurns + 3) % 4;
                    _crop = const Rect.fromLTRB(0, 0, 1, 1);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final a in _VideoAspect.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _applyAspect(a),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _aspect == a
                              ? scheme.secondaryContainer
                              : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(18),
                          border: _aspect == a
                              ? Border.all(color: scheme.primary, width: 1.2)
                              : null,
                        ),
                        child: Text(
                          a.label,
                          style: TextStyle(
                            color: _aspect == a
                                ? scheme.onSecondaryContainer
                                : scheme.onSurface,
                            fontSize: 12.5,
                            fontWeight: _aspect == a
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustControls() {
    final scheme = Theme.of(context).colorScheme;
    final val = _adj[_adjustKey]!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  '${(val * 100).round()}',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Expanded(
                child: Slider(
                  min: _adjustKey.min,
                  max: 1.0,
                  value: val.clamp(_adjustKey.min, 1.0),
                  onChanged: (v) => setState(() => _adj[_adjustKey] = v),
                ),
              ),
              IconButton(
                tooltip: 'Reset ${_adjustKey.label}',
                color: scheme.onSurfaceVariant,
                iconSize: 20,
                onPressed: () => setState(() => _adj[_adjustKey] = 0),
                icon: const Icon(Icons.replay_rounded),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 76,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              for (final k in _VideoAdjustKey.values)
                _ExpressiveToolTile(
                  label: k.label,
                  icon: k.icon,
                  active: _adjustKey == k,
                  dot: _adj[k]!.abs() > 0.005,
                  onTap: () => setState(() => _adjustKey = k),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterControls() {
    return SizedBox(
      height: 82,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        children: [
          for (final f in FilterPreset.values)
            _ExpressiveToolTile(
              label: f.label,
              icon: Icons.auto_awesome_outlined,
              active: preset == f,
              onTap: () => setState(() => preset = f),
            ),
        ],
      ),
    );
  }

  Widget _buildAudioControls() {
    final scheme = Theme.of(context).colorScheme;
    Widget gainRow(String label, double value, ValueChanged<double> change) {
      return Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5),
            ),
          ),
          Expanded(
            child: Slider(
              value: value.clamp(0, 1000),
              max: 1000,
              onChanged: (v) {
                setState(() {
                  change(v);
                  if (label == 'Suara video') _muted = v <= 0.1;
                });
                updateGain();
              },
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '${value.round()}%',
              textAlign: TextAlign.right,
              style: TextStyle(color: scheme.onSurface, fontSize: 12),
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          gainRow('Suara video', volume, (v) => volume = v),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                  ),
                  onPressed: picking ? null : pickMusic,
                  icon: const Icon(Icons.library_music_outlined, size: 18),
                  label: Text(
                    track == null ? 'Tambah musik lokal' : 'Ganti musik',
                  ),
                ),
              ),
              if (track != null)
                IconButton(
                  tooltip: 'Hapus musik',
                  color: scheme.onSurfaceVariant,
                  onPressed: () {
                    pause();
                    music?.dispose();
                    setState(() {
                      music = null;
                      track = null;
                      uri = null;
                    });
                    updateGain();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          if (track != null) ...[
            gainRow('Musik', songVolume, (v) => songVolume = v),
            RangeSlider(
              values: track!,
              min: 0,
              max: music!.value.duration.inMilliseconds.toDouble(),
              onChanged: (v) {
                if (v.end.round() <= v.start.round()) return;
                pause();
                final len = music!.value.duration.inMilliseconds.toDouble();
                setState(() {
                  if (v.start != track!.start) {
                    track = RangeValues(
                      v.start,
                      math.min(len, v.start + track!.end - track!.start),
                    );
                  } else {
                    track = RangeValues(
                      math
                          .max(0.0, v.end - duration)
                          .clamp(track!.start, v.end),
                      v.end,
                    );
                  }
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final scheme = Theme.of(context).colorScheme;
    const items = [
      (_VideoTab.potong, 'Potong'),
      (_VideoTab.pangkas, 'Pangkas'),
      (_VideoTab.sesuaikan, 'Sesuaikan'),
      (_VideoTab.filter, 'Filter'),
      (_VideoTab.teks, 'Teks'),
      (_VideoTab.audio, 'Audio'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (tab, label) in items)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => setState(() => _tab = tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: _tab == tab
                          ? scheme.secondaryContainer
                          : Colors.transparent,
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: _tab == tab
                            ? scheme.onSecondaryContainer
                            : scheme.onSurfaceVariant,
                        fontWeight: _tab == tab
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = trim;
    final vignette = _adj[_VideoAdjustKey.vignette]!;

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
            child: failed
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Video tidak dapat dibuka.',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Kembali'),
                        ),
                      ],
                    ),
                  )
                : r == null
                ? const Center(child: CircularProgressIndicator())
                : AbsorbPointer(
                    absorbing: saving,
                    child: Column(
                      children: [
                        _buildTopBar(),
                        if (saving) const LinearProgressIndicator(),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: scheme.outlineVariant.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: LayoutBuilder(
                            builder: (context, constraints) {
                              final box = Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              );
                              final vidRect = _fitVideoRect(box);
                              final cropPx = Rect.fromLTRB(
                                vidRect.left + _crop.left * vidRect.width,
                                vidRect.top + _crop.top * vidRect.height,
                                vidRect.left + _crop.right * vidRect.width,
                                vidRect.top + _crop.bottom * vidRect.height,
                              );
                              final sScale = _straighten.abs() > 0.01
                                  ? PhotoColorMatrix.straightenScale(
                                      vidRect.width,
                                      vidRect.height,
                                      _straighten,
                                    )
                                  : 1.0;

                              final videoLayer = ColorFiltered(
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
                                      child: VideoPlayer(player),
                                    ),
                                  ),
                                ),
                              );

                              final stack = Stack(
                                children: [
                                  Positioned.fromRect(
                                    rect: vidRect,
                                    child: ClipRect(child: videoLayer),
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
                                                  (vignette * 0.75).clamp(
                                                    0.0,
                                                    0.85,
                                                  ),
                                                ),
                                              ],
                                              stops: const [0.0, 0.45, 1.0],
                                            ),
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
                                            selectedIndex:
                                                _tab == _VideoTab.teks
                                                ? _captionIndex
                                                : null,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (_tab == _VideoTab.teks &&
                                      _captions.isNotEmpty)
                                    CaptionDeleteBadge(
                                      cropRect: cropPx,
                                      caption: _caption,
                                      onDelete: _deleteCaption,
                                    ),
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: CustomPaint(
                                        painter: _VideoCropPainter(
                                          cropRect: cropPx,
                                          showGrid:
                                              _tab == _VideoTab.pangkas &&
                                              _draggingCrop,
                                          showHandles:
                                              _tab == _VideoTab.pangkas,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    child: _buildPlaybackOverlay(),
                                  ),
                                ],
                              );

                              if (_tab == _VideoTab.teks) {
                                return GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onDoubleTap: () {
                                    if (_captions.isNotEmpty) {
                                      _enterText(edit: true);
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
                                        _caption.scale =
                                            (_pinchStartScale * d.scale).clamp(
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
                                        (_caption.center.dx + dx).clamp(
                                          0.0,
                                          1.0,
                                        ),
                                        (_caption.center.dy + dy).clamp(
                                          0.0,
                                          1.0,
                                        ),
                                      );
                                    });
                                  },
                                  child: stack,
                                );
                              }

                              if (_tab == _VideoTab.pangkas) {
                                return GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onPanStart: (d) {
                                    final hit = _hitTestCrop(
                                      d.localPosition,
                                      vidRect,
                                    );
                                    if (hit.isNotEmpty) {
                                      setState(() {
                                        _activeHandle = hit;
                                        _draggingCrop = true;
                                      });
                                    }
                                  },
                                  onPanUpdate: (d) {
                                    if (_activeHandle != null) {
                                      _updateCrop(d.delta, vidRect);
                                    }
                                  },
                                  onPanEnd: (_) => setState(() {
                                    _activeHandle = null;
                                    _draggingCrop = false;
                                  }),
                                  child: stack,
                                );
                              }

                              return stack;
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
                              padding: const EdgeInsets.only(top: 8, bottom: 2),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  switch (_tab) {
                                    _VideoTab.potong => _buildTrimControls(),
                                    _VideoTab.pangkas => _buildCropControls(),
                                    _VideoTab.sesuaikan =>
                                      _buildAdjustControls(),
                                    _VideoTab.filter => _buildFilterControls(),
                                    _VideoTab.teks => EditorTextToolbar(
                                      captions: _captions,
                                      selectedIndex: _captionIndex,
                                      onSelectIndex: (i) =>
                                          setState(() => _captionIndex = i),
                                      onAddText: () => _enterText(),
                                      onEditText: () => _enterText(edit: true),
                                      onDeleteText: _deleteCaption,
                                      onChanged: () => setState(() {}),
                                    ),
                                    _VideoTab.audio => _buildAudioControls(),
                                  },
                                  _buildTabBar(),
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
      ),
    );
  }
}

class _RoundTransformBtn extends StatelessWidget {
  const _RoundTransformBtn({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: 52,
          height: 48,
          decoration: BoxDecoration(
            color: active
                ? scheme.secondaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(24),
            border: active
                ? Border.all(color: scheme.primary, width: 1.2)
                : null,
          ),
          child: Icon(
            icon,
            color: active ? scheme.onSecondaryContainer : scheme.onSurface,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _ExpressiveToolTile extends StatelessWidget {
  const _ExpressiveToolTile({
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
              Container(
                width: 78,
                height: 46,
                decoration: BoxDecoration(
                  color: active
                      ? scheme.secondaryContainer
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                  border: active
                      ? Border.all(color: scheme.primary, width: 1.2)
                      : null,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      icon,
                      color: active
                          ? scheme.onSecondaryContainer
                          : scheme.onSurface,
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
                            color: scheme.tertiary,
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

class _VideoCropPainter extends CustomPainter {
  const _VideoCropPainter({
    required this.cropRect,
    required this.showGrid,
    required this.showHandles,
  });

  final Rect cropRect;
  final bool showGrid;
  final bool showHandles;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Path()
      ..addRect(Offset.zero & size)
      ..addRect(cropRect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      outer,
      Paint()
        ..color = showHandles
            ? const Color(0x99000000)
            : const Color(0xE6000000),
    );

    if (!showHandles) return;
    canvas.drawRect(
      cropRect,
      Paint()
        ..color = Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    if (showGrid) {
      final gp = Paint()
        ..color = Colors.white38
        ..strokeWidth = 0.8;
      for (var i = 1; i <= 2; i++) {
        final x = cropRect.left + cropRect.width * i / 3;
        final y = cropRect.top + cropRect.height * i / 3;
        canvas.drawLine(Offset(x, cropRect.top), Offset(x, cropRect.bottom), gp);
        canvas.drawLine(Offset(cropRect.left, y), Offset(cropRect.right, y), gp);
      }
    }
    final hp = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const arm = 22.0;
    canvas.drawLine(cropRect.topLeft, cropRect.topLeft + const Offset(arm, 0), hp);
    canvas.drawLine(cropRect.topLeft, cropRect.topLeft + const Offset(0, arm), hp);
    canvas.drawLine(cropRect.topRight, cropRect.topRight + const Offset(-arm, 0), hp);
    canvas.drawLine(cropRect.topRight, cropRect.topRight + const Offset(0, arm), hp);
    canvas.drawLine(cropRect.bottomLeft, cropRect.bottomLeft + const Offset(arm, 0), hp);
    canvas.drawLine(cropRect.bottomLeft, cropRect.bottomLeft + const Offset(0, -arm), hp);
    canvas.drawLine(cropRect.bottomRight, cropRect.bottomRight + const Offset(-arm, 0), hp);
    canvas.drawLine(cropRect.bottomRight, cropRect.bottomRight + const Offset(0, -arm), hp);
  }

  @override
  bool shouldRepaint(_VideoCropPainter old) =>
      old.cropRect != cropRect ||
      old.showGrid != showGrid ||
      old.showHandles != showHandles;
}

class _BarThumbShape extends SliderComponentShape {
  const _BarThumbShape();
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(6, 18);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final rect = Rect.fromCenter(center: center, width: 3.5, height: 18);
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2)),
      Paint()..color = sliderTheme.thumbColor ?? Colors.white,
    );
  }
}
