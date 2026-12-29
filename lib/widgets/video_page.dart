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
/// The player is only created while [active] and released as soon as the user
/// swipes away, so a long list of videos never holds several decoders.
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
  });

  final MediaItem item;
  final bool active;
  final GalleryBackend backend;
  final AppSettings settings;
  final bool chromeVisible;
  final double controlsBottom;
  final VoidCallback onToggleChrome;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  String? _error;
  bool _muted = false;
  bool _loop = false;
  bool _landscape = false;
  double _speed = 1.0;
  bool _resumeOnForeground = false;
  String? _seekHint;

  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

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
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.paused) {
      _resumeOnForeground = c.value.isPlaying;
      c.pause();
    } else if (state == AppLifecycleState.resumed && _resumeOnForeground) {
      _resumeOnForeground = false;
      c.play();
    }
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
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted && _controller == c) {
        setState(() => _error = 'Video tidak dapat diputar di dalam aplikasi.');
      }
    }
  }

  void _stop() {
    final c = _controller;
    _controller = null;
    c?.dispose();
    _setLandscape(false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final c = _controller;
    _controller = null;
    c?.dispose();
    if (_landscape) {
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _setLandscape(bool on) {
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
    if (mounted) setState(() {});
  }

  void _togglePlay() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      c.pause();
    } else {
      if (c.value.position >= c.value.duration) c.seekTo(Duration.zero);
      c.play();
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
    setState(() => _seekHint = seconds > 0 ? '+$seconds dtk' : '$seconds dtk');
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _seekHint = null);
    });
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
          onTap: widget.onToggleChrome,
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
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                _seekHint!,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        if (ready)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !widget.chromeVisible,
              child: AnimatedOpacity(
                opacity: widget.chromeVisible ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: c,
                  builder: (context, v, _) {
                    final total = v.duration.inMilliseconds;
                    final pos = v.position.inMilliseconds.clamp(0, total > 0 ? total : 1);
                    return Stack(
                      children: [
                        Center(
                          child: IconButton.filled(
                            iconSize: 38,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                              foregroundColor: Colors.white,
                              fixedSize: const Size(76, 76),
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
                          left: 12,
                          right: 12,
                          bottom: widget.controlsBottom,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 6, 6, 4),
                            decoration: BoxDecoration(
                              color: const Color(0xCC1C1030),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      _clock(v.position),
                                      style: const TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                    Expanded(
                                      child: SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          activeTrackColor: scheme.tertiary,
                                          thumbColor: scheme.tertiary,
                                          inactiveTrackColor: Colors.white24,
                                          trackHeight: 4,
                                        ),
                                        child: Slider(
                                          min: 0,
                                          max: (total > 0 ? total : 1).toDouble(),
                                          value: pos.toDouble(),
                                          onChanged: (x) => c.seekTo(Duration(milliseconds: x.round())),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _clock(v.duration),
                                      style: const TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    IconButton(
                                      tooltip: 'Mundur 10 detik',
                                      color: Colors.white,
                                      onPressed: () => _seekBy(-10),
                                      icon: const Icon(Icons.replay_10_rounded),
                                    ),
                                    IconButton(
                                      tooltip: 'Maju 10 detik',
                                      color: Colors.white,
                                      onPressed: () => _seekBy(10),
                                      icon: const Icon(Icons.forward_10_rounded),
                                    ),
                                    PopupMenuButton<double>(
                                      tooltip: 'Kecepatan',
                                      initialValue: _speed,
                                      onSelected: (s) {
                                        setState(() => _speed = s);
                                        c.setPlaybackSpeed(s);
                                      },
                                      itemBuilder: (_) => [
                                        for (final s in _speeds)
                                          PopupMenuItem(value: s, child: Text('${s}x')),
                                      ],
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                        child: Text(
                                          '${_speed}x',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: _muted ? 'Suarakan' : 'Bisukan',
                                      color: Colors.white,
                                      onPressed: () {
                                        setState(() => _muted = !_muted);
                                        c.setVolume(_muted ? 0 : 1);
                                      },
                                      icon: Icon(
                                        _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Ulangi',
                                      color: _loop ? scheme.tertiary : Colors.white,
                                      onPressed: () {
                                        setState(() => _loop = !_loop);
                                        c.setLooping(_loop);
                                      },
                                      icon: Icon(_loop ? Icons.repeat_one_rounded : Icons.repeat_rounded),
                                    ),
                                    IconButton(
                                      tooltip: 'Layar penuh',
                                      color: Colors.white,
                                      onPressed: () => _setLandscape(!_landscape),
                                      icon: Icon(
                                        _landscape
                                            ? Icons.fullscreen_exit_rounded
                                            : Icons.fullscreen_rounded,
                                      ),
                                    ),
                                  ],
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
