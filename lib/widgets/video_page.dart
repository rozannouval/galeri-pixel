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

/// One page of the media viewer that plays a video inside the app.
/// Controls auto-hide after 2.8 s while playing and stay sleek & non-obstructive.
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
    this.onAutoHide,
    this.onFullscreenChanged,
  });

  final MediaItem item;
  final bool active;
  final GalleryBackend backend;
  final AppSettings settings;
  final bool chromeVisible;
  final double controlsBottom;
  final VoidCallback onToggleChrome;
  final VoidCallback? onAutoHide;
  final ValueChanged<bool>? onFullscreenChanged;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  String? _error;
  bool _muted = false;
  bool _loop = false;
  bool _landscape = false;
  bool _scrubbing = false;
  double _speed = 1.0;
  bool _resumeOnForeground = false;
  String? _seekHint;
  bool _seekHintRight = false;

  Timer? _hideTimer;
  Timer? _hintTimer;

  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
  static const _autoHideDelay = Duration(milliseconds: 2800);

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
    if (!widget.chromeVisible || _scrubbing || c == null || !c.value.isInitialized) {
      return;
    }
    if (!c.value.isPlaying) return;
    _hideTimer = Timer(_autoHideDelay, () {
      if (!mounted || _scrubbing) return;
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
    });
    try {
      await c.initialize();
      if (!mounted || _controller != c) return;
      await c.setLooping(_loop);
      await c.setVolume(_muted ? 0 : 1);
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

  void _stop() {
    _hideTimer?.cancel();
    _hintTimer?.cancel();
    final c = _controller;
    _controller = null;
    c?.dispose();
    _setLandscape(false, notify: false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _hintTimer?.cancel();
    final c = _controller;
    _controller = null;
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

  void _togglePlay() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      c.pause();
      _hideTimer?.cancel();
    } else {
      if (c.value.position >= c.value.duration) c.seekTo(Duration.zero);
      c.play();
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

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            widget.onToggleChrome();
          },
          child: ready
              ? Center(
                  child: AspectRatio(
                    aspectRatio: c.value.aspectRatio,
                    child: VideoPlayer(c),
                  ),
                )
              : poster,
        ),
        if (ready)
          Positioned.fill(
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onDoubleTap: () => _seekBy(-10),
                  ),
                ),
                const Spacer(),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onDoubleTap: () => _seekBy(10),
                  ),
                ),
              ],
            ),
          ),
        if (widget.active && c != null && !ready && _error == null)
          const Center(child: CircularProgressIndicator()),
        if (_error != null)
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.white70, size: 40),
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                FilledButton.tonalIcon(
                  onPressed: () => widget.backend.action('open_with', [widget.item.id]),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Buka dengan aplikasi lain'),
                ),
              ],
            ),
          ),
        if (_seekHint != null)
          Align(
            alignment: _seekHintRight ? const Alignment(0.65, 0) : const Alignment(-0.65, 0),
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _seekHintRight ? Icons.fast_forward_rounded : Icons.fast_rewind_rounded,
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
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !widget.chromeVisible,
              child: AnimatedOpacity(
                opacity: widget.chromeVisible ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: c,
                  builder: (context, v, _) {
                    final total = v.duration.inMilliseconds;
                    final pos = v.position.inMilliseconds.clamp(0, total > 0 ? total : 1);
                    return Stack(
                      children: [
                        Center(
                          child: IconButton.filled(
                            iconSize: 32,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black45,
                              foregroundColor: Colors.white,
                              fixedSize: const Size(56, 56),
                            ),
                            tooltip: v.isPlaying ? 'Jeda' : 'Putar',
                            onPressed: _togglePlay,
                            icon: Icon(
                              v.isPlaying
                                  ? Icons.pause_rounded
                                  : (v.position >= v.duration && total > 0
                                      ? Icons.replay_rounded
                                      : Icons.play_arrow_rounded),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: EdgeInsets.fromLTRB(
                              12,
                              26,
                              4,
                              widget.controlsBottom,
                            ),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0xB0000000)],
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    _clock(v.position),
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontFeatures: [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: scheme.tertiary,
                                      thumbColor: scheme.tertiary,
                                      inactiveTrackColor: Colors.white30,
                                      overlayShape: const RoundSliderOverlayShape(
                                        overlayRadius: 14,
                                      ),
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 6,
                                      ),
                                      trackHeight: 3,
                                    ),
                                    child: Slider(
                                      min: 0,
                                      max: (total > 0 ? total : 1).toDouble(),
                                      value: pos.toDouble(),
                                      onChangeStart: (_) {
                                        _scrubbing = true;
                                        _hideTimer?.cancel();
                                      },
                                      onChanged: (x) =>
                                          c.seekTo(Duration(milliseconds: x.round())),
                                      onChangeEnd: (_) {
                                        _scrubbing = false;
                                        _scheduleHide();
                                      },
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    _clock(v.duration),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11.5,
                                      fontFeatures: [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: _muted ? 'Suarakan' : 'Bisukan',
                                  color: Colors.white,
                                  iconSize: 20,
                                  visualDensity: VisualDensity.compact,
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
                                PopupMenuButton<String>(
                                  tooltip: 'Opsi pemutaran',
                                  iconColor: Colors.white,
                                  iconSize: 20,
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.tune_rounded),
                                  onOpened: () => _hideTimer?.cancel(),
                                  onCanceled: _scheduleHide,
                                  onSelected: (val) {
                                    if (val == 'loop') {
                                      setState(() => _loop = !_loop);
                                      c.setLooping(_loop);
                                    } else if (val.startsWith('speed:')) {
                                      final s = double.parse(val.substring(6));
                                      setState(() => _speed = s);
                                      c.setPlaybackSpeed(s);
                                    }
                                    _scheduleHide();
                                  },
                                  itemBuilder: (_) => [
                                    CheckedPopupMenuItem<String>(
                                      value: 'loop',
                                      checked: _loop,
                                      child: const Text('Ulangi video'),
                                    ),
                                    const PopupMenuDivider(),
                                    for (final s in _speeds)
                                      CheckedPopupMenuItem<String>(
                                        value: 'speed:$s',
                                        checked: (_speed - s).abs() < 0.01,
                                        child: Text('Kecepatan ${s}x'),
                                      ),
                                  ],
                                ),
                                IconButton(
                                  tooltip: 'Layar penuh',
                                  color: Colors.white,
                                  iconSize: 22,
                                  visualDensity: VisualDensity.compact,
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
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}
