import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';

String _clock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// Smooth, responsive in-app video player with:
/// - Single gesture surface (no competing GestureDetector lag)
/// - Throttled drag scrubbing with floating timestamp preview
/// - Buffered progress bar & buffering indicator
/// - Clean Material 3 Expressive bottom sheet for speed & loop
/// - Fit / Cover toggle & true landscape fullscreen
class VideoPage extends StatefulWidget {
  const VideoPage({
    super.key,
    required this.item,
    required this.active,
    required this.backend,
    required this.settings,
    required this.chromeVisible,
    required this.controlsBottom,
    required this.onToggleChrome,
    this.onShowChrome,
    this.onAutoHide,
    this.onFullscreenChanged,
    this.onFrameCaptured,
  });

  final MediaItem item;
  final bool active;
  final GalleryBackend backend;
  final AppSettings settings;
  final bool chromeVisible;
  final double controlsBottom;
  final VoidCallback onToggleChrome;
  final VoidCallback? onShowChrome;
  final VoidCallback? onAutoHide;
  final ValueChanged<bool>? onFullscreenChanged;
  final ValueChanged<SavedMediaResult>? onFrameCaptured;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  String? _error;
  bool _muted = false;
  bool _loop = false;
  bool _landscape = false;
  bool _fillScreen = false;
  bool _scrubbing = false;
  bool _sheetOpen = false;
  bool _capturing = false;
  bool _wasCompleted = false;
  double? _dragMs;
  int _lastSeekSentMs = 0;
  double _speed = 1.0;
  bool _resumeOnForeground = false;
  String? _seekHint;
  bool _seekHintRight = false;
  Offset _lastDoubleTapPos = Offset.zero;

  Timer? _hideTimer;
  Timer? _hintTimer;

  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
  static const _autoHideDelay = Duration(milliseconds: 3000);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loop = widget.settings.videoLoop;
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(VideoPage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _start();
    } else if (!widget.active && old.active) {
      _stop();
    } else if (widget.chromeVisible && !old.chromeVisible) {
      _scheduleHide();
    } else if (!widget.chromeVisible && old.chromeVisible) {
      _hideTimer?.cancel();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.paused) {
      _resumeOnForeground = c.value.isPlaying;
      c.pause();
      _hideTimer?.cancel();
    } else if (state == AppLifecycleState.resumed && _resumeOnForeground) {
      _resumeOnForeground = false;
      c.play();
      _scheduleHide();
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    final c = _controller;
    if (!widget.chromeVisible ||
        _scrubbing ||
        _sheetOpen ||
        c == null ||
        !c.value.isInitialized) {
      return;
    }
    if (!c.value.isPlaying) return;
    _hideTimer = Timer(_autoHideDelay, () {
      if (!mounted || _scrubbing || _sheetOpen) return;
      final ctrl = _controller;
      if (ctrl != null && ctrl.value.isPlaying && widget.chromeVisible) {
        widget.onAutoHide?.call();
      }
    });
  }

  Future<void> _start() async {
    _stop();
    final c = VideoPlayerController.contentUri(Uri.parse(widget.item.uri));
    setState(() {
      _controller = c;
      _error = null;
      _dragMs = null;
    });
    try {
      await c.initialize();
      if (!mounted || _controller != c) return;
      c.addListener(_onPlayerUpdate);
      await c.setLooping(_loop);
      await c.setVolume(_muted ? 0 : 1);
      await c.setPlaybackSpeed(_speed);
      if (widget.settings.videoAutoplay) await c.play();
      if (mounted) {
        setState(() {});
        _scheduleHide();
      }
    } catch (_) {
      if (mounted && _controller == c) {
        setState(() => _error = 'Video tidak dapat diputar di dalam aplikasi.');
      }
    }
  }

  void _onPlayerUpdate() {
    final c = _controller;
    if (c == null || !c.value.isInitialized || !mounted) return;
    final dur = c.value.duration;
    final completed =
        c.value.isCompleted ||
        (dur.inMilliseconds > 0 &&
            c.value.position.inMilliseconds >= dur.inMilliseconds - 150 &&
            !c.value.isPlaying);
    if (completed && !_wasCompleted) {
      _wasCompleted = true;
      _hideTimer?.cancel();
      widget.onShowChrome?.call();
    } else if (!completed && _wasCompleted) {
      _wasCompleted = false;
    }
  }

  void _stop() {
    _hideTimer?.cancel();
    _hintTimer?.cancel();
    final c = _controller;
    _controller = null;
    c?.removeListener(_onPlayerUpdate);
    c?.dispose();
    _wasCompleted = false;
    _setLandscape(false, notify: false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _hintTimer?.cancel();
    final c = _controller;
    _controller = null;
    c?.removeListener(_onPlayerUpdate);
    c?.dispose();
    if (_landscape) {
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _setLandscape(bool on, {bool notify = true}) {
    if (_landscape == on) return;
    _landscape = on;
    if (on) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    if (notify) widget.onFullscreenChanged?.call(on);
    if (mounted) setState(() {});
  }

  Future<void> _togglePlay() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      await c.pause();
      _hideTimer?.cancel();
    } else {
      final totalMs = c.value.duration.inMilliseconds;
      final atEnd =
          c.value.isCompleted ||
          (totalMs > 0 && c.value.position.inMilliseconds >= totalMs - 300);
      if (atEnd) {
        _wasCompleted = false;
        await c.seekTo(Duration.zero);
        if (!mounted || _controller != c) return;
      }
      await c.play();
      _scheduleHide();
    }
  }

  Future<void> _captureFrame() async {
    final c = _controller;
    if (_capturing || c == null || !c.value.isInitialized) return;
    setState(() => _capturing = true);
    try {
      final posMs = c.value.position.inMilliseconds;
      final saved = await widget.backend.captureVideoFrame(
        widget.item.id,
        posMs,
      );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      widget.onFrameCaptured?.call(saved);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Gagal menangkap frame video: $e')),
          );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
      _scheduleHide();
    }
  }

  void _seekBy(int seconds) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    final dur = c.value.duration;
    var target = c.value.position + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    if (target > dur) target = dur;
    c.seekTo(target);
    _hintTimer?.cancel();
    setState(() {
      _seekHintRight = seconds > 0;
      _seekHint = seconds > 0 ? '+$seconds dtk' : '$seconds dtk';
    });
    _hintTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _seekHint = null);
    });
    _scheduleHide();
  }

  Future<void> _openPlaybackOptions(VideoPlayerController c) async {
    _sheetOpen = true;
    _hideTimer?.cancel();
    try {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setModalState) {
              final scheme = Theme.of(ctx).colorScheme;
              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Opsi pemutaran',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Kecepatan',
                        style: Theme.of(ctx).textTheme.labelLarge
                            ?.copyWith(color: scheme.primary),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final s in _speeds)
                            ChoiceChip(
                              label: Text(
                                '${s == s.roundToDouble() ? s.toInt() : s}x',
                              ),
                              selected: (_speed - s).abs() < 0.01,
                              onSelected: (_) {
                                setState(() => _speed = s);
                                setModalState(() {});
                                c.setPlaybackSpeed(s);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Material(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(18),
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          title: const Text('Ulangi video'),
                          value: _loop,
                          onChanged: (v) {
                            setState(() => _loop = v);
                            setModalState(() {});
                            c.setLooping(v);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      _sheetOpen = false;
      _scheduleHide();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = _controller;
    final ready = c != null && c.value.isInitialized;

    final poster = Center(
      child: Image(
        image: GapixImageProvider(
          backend: widget.backend,
          id: widget.item.id,
          size: 640,
        ),
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        return Stack(
          fit: StackFit.expand,
          children: [
            // Single clean gesture surface: no overlapping GestureDetector lag.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onToggleChrome,
              onDoubleTapDown: (d) => _lastDoubleTapPos = d.localPosition,
              onDoubleTap: () {
                if (!ready) return;
                if (_lastDoubleTapPos.dx < w * 0.35) {
                  _seekBy(-10);
                } else if (_lastDoubleTapPos.dx > w * 0.65) {
                  _seekBy(10);
                } else {
                  _togglePlay();
                }
              },
              child: ready
                  ? _fillScreen
                        ? FittedBox(
                            fit: BoxFit.cover,
                            clipBehavior: Clip.hardEdge,
                            child: SizedBox(
                              width: c.value.size.width > 0
                                  ? c.value.size.width
                                  : 16,
                              height: c.value.size.height > 0
                                  ? c.value.size.height
                                  : 9,
                              child: VideoPlayer(c),
                            ),
                          )
                        : Center(
                            child: AspectRatio(
                              aspectRatio: c.value.aspectRatio,
                              child: VideoPlayer(c),
                            ),
                          )
                  : poster,
            ),
            if (widget.active && c != null && !ready && _error == null)
              const Center(child: CircularProgressIndicator()),
            if (_error != null)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.white70,
                      size: 42,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          widget.backend.action('open_with', [widget.item.id]),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('Buka dengan aplikasi lain'),
                    ),
                  ],
                ),
              ),
            if (_seekHint != null)
              Align(
                alignment: _seekHintRight
                    ? const Alignment(0.66, 0)
                    : const Alignment(-0.66, 0),
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _seekHintRight
                              ? Icons.fast_forward_rounded
                              : Icons.fast_rewind_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _seekHint!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (ready)
              ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: c,
                builder: (context, v, _) {
                  final total = v.duration.inMilliseconds;
                  final safeTotal = total > 0 ? total : 1;
                  final posMs =
                      (_dragMs ?? v.position.inMilliseconds.toDouble()).clamp(
                        0.0,
                        safeTotal.toDouble(),
                      );
                  final bufferedMs = v.buffered.isNotEmpty
                      ? v.buffered.last.end.inMilliseconds
                            .clamp(0, safeTotal)
                            .toDouble()
                      : 0.0;
                  final ended =
                      v.isCompleted ||
                      (total > 0 &&
                          v.position.inMilliseconds >= total - 300 &&
                          !v.isPlaying);
                  final speedLabel = _speed == _speed.roundToDouble()
                      ? '${_speed.toInt()}x'
                      : '${_speed}x';

                  return Stack(
                    children: [
                      if (v.isBuffering && !_scrubbing)
                        const Center(
                          child: IgnorePointer(
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ),
                      Positioned.fill(
                        child: IgnorePointer(
                          ignoring: !widget.chromeVisible,
                          child: AnimatedOpacity(
                            opacity: widget.chromeVisible ? 1 : 0,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeInOut,
                            child: Stack(
                              children: [
                                // Compact expressive center controls: -10s / Play / +10s
                                Positioned.fill(
                                  top: MediaQuery.paddingOf(context).top + 52,
                                  bottom: widget.controlsBottom + 78,
                                  child: Center(
                                    child: AnimatedScale(
                                      scale: widget.chromeVisible ? 1.0 : 0.92,
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton.filled(
                                            tooltip: 'Mundur 10 detik',
                                            style: IconButton.styleFrom(
                                              backgroundColor: const Color(
                                                0x8A0D0916,
                                              ),
                                              foregroundColor: Colors.white,
                                              fixedSize: const Size(46, 46),
                                            ),
                                            onPressed: () => _seekBy(-10),
                                            icon: const Icon(
                                              Icons.replay_10_rounded,
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          IconButton.filled(
                                            tooltip: v.isPlaying
                                                ? 'Jeda'
                                                : 'Putar',
                                            style: IconButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xA80D0916,
                                              ),
                                              foregroundColor: Colors.white,
                                              fixedSize: const Size(58, 58),
                                            ),
                                            onPressed: _togglePlay,
                                            icon: AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 160,
                                              ),
                                              child: Icon(
                                                v.isPlaying
                                                    ? Icons.pause_rounded
                                                    : (ended
                                                          ? Icons.replay_rounded
                                                          : Icons
                                                                .play_arrow_rounded),
                                                key: ValueKey(
                                                  v.isPlaying
                                                      ? 'pause'
                                                      : (ended
                                                            ? 'replay'
                                                            : 'play'),
                                                ),
                                                size: 32,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          IconButton.filled(
                                            tooltip: 'Maju 10 detik',
                                            style: IconButton.styleFrom(
                                              backgroundColor: const Color(
                                                0x8A0D0916,
                                              ),
                                              foregroundColor: Colors.white,
                                              fixedSize: const Size(46, 46),
                                            ),
                                            onPressed: () => _seekBy(10),
                                            icon: const Icon(
                                              Icons.forward_10_rounded,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Floating scrub preview pill while dragging
                                if (_scrubbing && constraints.maxHeight > 450)
                                  Positioned(
                                    bottom: widget.controlsBottom + 96,
                                    left: 0,
                                    right: 0,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xCC0D0916),
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                        child: Text(
                                          '${_clock(Duration(milliseconds: posMs.round()))} / ${_clock(v.duration)}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: PlaybackTimeline(
                                    position: Duration(
                                      milliseconds: posMs.round(),
                                    ),
                                    duration: v.duration,
                                    bottomPadding: widget.controlsBottom,
                                    slider: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        activeTrackColor: Colors.white,
                                        thumbColor: Colors.white,
                                        inactiveTrackColor: Colors.white30,
                                        overlayColor: scheme.primary.withValues(
                                          alpha: 0.22,
                                        ),
                                        overlayShape:
                                            const RoundSliderOverlayShape(
                                              overlayRadius: 14,
                                            ),
                                        thumbShape: const RoundSliderThumbShape(
                                          enabledThumbRadius: 7,
                                        ),
                                        trackHeight: 3.5,
                                        trackShape:
                                            const RoundedRectSliderTrackShape(),
                                      ),
                                      child: Slider(
                                        min: 0,
                                        secondaryTrackValue: bufferedMs,
                                        secondaryActiveColor: Colors.white54,
                                        max: safeTotal.toDouble(),
                                        value: posMs,
                                        onChangeStart: (x) {
                                          _hideTimer?.cancel();
                                          setState(() {
                                            _scrubbing = true;
                                            _dragMs = x;
                                          });
                                        },
                                        onChanged: (x) {
                                          setState(() => _dragMs = x);
                                          final now = DateTime.now()
                                              .millisecondsSinceEpoch;
                                          if (now - _lastSeekSentMs >= 120) {
                                            _lastSeekSentMs = now;
                                            c.seekTo(
                                              Duration(
                                                milliseconds: x.round(),
                                              ),
                                            );
                                          }
                                        },
                                        onChangeEnd: (x) {
                                          c.seekTo(
                                            Duration(milliseconds: x.round()),
                                          );
                                          setState(() {
                                            _scrubbing = false;
                                            _dragMs = null;
                                          });
                                          _scheduleHide();
                                        },
                                      ),
                                    ),
                                    actions: [
                                      IconButton(
                                        tooltip: 'Tangkap frame penuh',
                                        color: Colors.white,
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        constraints:
                                            const BoxConstraints.tightFor(
                                              width: 36,
                                              height: 36,
                                            ),
                                        onPressed: _capturing
                                            ? null
                                            : _captureFrame,
                                        icon: _capturing
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
                                                    ),
                                              )
                                            : const Icon(
                                                Icons.screenshot_rounded,
                                              ),
                                      ),
                                      IconButton(
                                        tooltip: _muted
                                            ? 'Suarakan'
                                            : 'Bisukan',
                                        color: Colors.white,
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        constraints:
                                            const BoxConstraints.tightFor(
                                              width: 36,
                                              height: 36,
                                            ),
                                        onPressed: () {
                                          setState(() => _muted = !_muted);
                                          c.setVolume(_muted ? 0 : 1);
                                          _scheduleHide();
                                        },
                                        icon: Icon(
                                          _muted
                                              ? Icons.volume_off_rounded
                                              : Icons.volume_up_rounded,
                                        ),
                                      ),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          minimumSize: const Size(36, 36),
                                          maximumSize: const Size(48, 36),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () =>
                                            _openPlaybackOptions(c),
                                        child: Text(
                                          speedLabel,
                                          maxLines: 1,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: _fillScreen
                                            ? 'Pas layar'
                                            : 'Isi layar',
                                        color: Colors.white,
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        constraints:
                                            const BoxConstraints.tightFor(
                                              width: 36,
                                              height: 36,
                                            ),
                                        onPressed: () {
                                          setState(
                                            () => _fillScreen = !_fillScreen,
                                          );
                                          _scheduleHide();
                                        },
                                        icon: Icon(
                                          _fillScreen
                                              ? Icons.fit_screen_rounded
                                              : Icons.crop_free_rounded,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Layar penuh',
                                        color: Colors.white,
                                        iconSize: 21,
                                        padding: EdgeInsets.zero,
                                        constraints:
                                            const BoxConstraints.tightFor(
                                              width: 36,
                                              height: 36,
                                            ),
                                        onPressed: () {
                                          _setLandscape(!_landscape);
                                          _scheduleHide();
                                        },
                                        icon: Icon(
                                          _landscape
                                              ? Icons.fullscreen_exit_rounded
                                              : Icons.fullscreen_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

/// Keep the track independent of timestamps, font scaling and action count.
class PlaybackTimeline extends StatelessWidget {
  const PlaybackTimeline({
    super.key,
    required this.position,
    required this.duration,
    required this.slider,
    required this.actions,
    this.bottomPadding = 0,
  });
  final Duration position, duration;
  final Widget slider;
  final List<Widget> actions;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color(0x88080510),
            Color(0xE6080510),
          ],
          stops: [0.0, 0.42, 1.0],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(4, 18, 4, bottomPadding + 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 36, width: double.infinity, child: slider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${_clock(position)} / ${_clock(duration)}',
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButtonTheme(
                    data: IconButtonThemeData(
                      style: IconButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: actions),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
