import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../utils/color_matrix.dart';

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

class _VideoEditorScreenState extends State<VideoEditorScreen>
    with WidgetsBindingObserver {
  late final player = VideoPlayerController.contentUri(
    Uri.parse(widget.item.uri),
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );
  VideoPlayerController? music;
  RangeValues? trim, cut, track;
  String? uri;
  int tab = 0, adjust = 0;
  final values = List.filled(4, 0.0);
  FilterPreset preset = FilterPreset.asli;
  double volume = 100, songVolume = 35;
  bool saving = false, failed = false, seeking = false, picking = false;
  int generation = 0;
  double get total => player.value.duration.inMilliseconds.toDouble();
  double get removed => cut == null ? 0 : cut!.end - cut!.start;
  double get duration => trim!.end - trim!.start - removed;
  List<double> get matrix => PhotoColorMatrix.compose(
    brightness: values[0],
    contrast: values[1],
    saturation: values[2],
    warmth: values[3],
    preset: preset,
  );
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
    if (seeking || !mounted) return;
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

  Duration ms(double v) => Duration(milliseconds: v.round());
  String time(double v) =>
      '${ms(v).toString().split('.').first}.${v.round() % 1000 ~/ 100}';
  Future<void> play() async {
    if (player.value.isPlaying) {
      pause();
      return;
    }
    final version = ++generation;
    await player.seekTo(ms(trim!.start));
    if (!mounted || version != generation) return;
    if (track != null) await music!.seekTo(ms(track!.start));
    if (!mounted || version != generation) return;
    await Future.wait([player.play(), if (music != null) music!.play()]);
  }

  void updateGain() {
    // ExoPlayer limits individual preview gains to unity. Preserve their ratio.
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
      final path = await const MethodChannel('id.localgallery.lan/gallery')
          .invokeMethod<String>('pickMusic');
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

  Future<void> save() async {
    pause();
    setState(() => saving = true);
    try {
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
      });
      if (mounted) Navigator.pop(context, result);
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menyimpan video. $e')));
      }
    }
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

  Widget interval(
    String title,
    RangeValues r,
    double min,
    double max,
    ValueChanged<RangeValues> change, {
    bool audio = false,
  }) {
    return Column(
      children: [
        TextButton.icon(
          onPressed: () => enterRange(title, r, min, max, change, audio: audio),
          icon: const Icon(Icons.schedule, size: 17),
          label: Text('$title   ${time(r.start)} – ${time(r.end)}'),
        ),
        RangeSlider(
          values: r,
          min: min,
          max: max,
          onChanged: (v) {
            if (v.end.round() <= v.start.round()) return;
            pause();
            setState(() {
              change(v);
              if (track != null) track = fitMusic(track!, duration);
            });
          },
          onChangeEnd: (v) {
            if (!audio) player.seekTo(ms(v.start));
          },
        ),
      ],
    );
  }

  Widget gain(String label, double value, ValueChanged<double> change) =>
      Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              TextButton(
                onPressed: () {
                  setState(() => change(100));
                  updateGain();
                },
                child: Text('${value.round()}%'),
              ),
            ],
          ),
          Slider(
            value: value,
            max: 1000,
            divisions: 1000,
            label: '${value.round()}%',
            onChanged: (v) {
              setState(() => change(v));
              updateGain();
            },
          ),
        ],
      );
  Widget controls() {
    final r = trim!;
    const labels = ['Kecerahan', 'Kontras', 'Saturasi', 'Suhu'];
    return Column(
      children: [
        if (tab == 0) ...[
          interval('Pangkas', r, 0, total, (v) {
            trim = v;
            cut = null;
          }),
          if (r.end - r.start > 300)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Buang bagian tengah'),
              value: cut != null,
              onChanged: (on) {
                pause();
                setState(() {
                  final third = (r.end - r.start) / 3;
                  cut = on ? RangeValues(r.start + third, r.end - third) : null;
                  if (track != null) track = fitMusic(track!, duration);
                });
              },
            ),
          if (cut != null)
            interval('Hapus', cut!, r.start + 1, r.end - 1, (v) => cut = v),
        ] else if (tab == 1) ...[
          Wrap(
            spacing: 6,
            children: [
              for (var i = 0; i < labels.length; i++)
                ChoiceChip(
                  showCheckmark: false,
                  label: Text(labels[i]),
                  selected: i == adjust,
                  onSelected: (_) => setState(() => adjust = i),
                ),
            ],
          ),
          Slider(
            value: values[adjust],
            min: -1,
            max: 1,
            divisions: 200,
            label: '${(100 * values[adjust]).round()}',
            onChanged: (v) => setState(() => values[adjust] = v),
          ),
          TextButton(
            onPressed: () => setState(() => values[adjust] = 0),
            child: Text('Atur ulang ${labels[adjust].toLowerCase()}'),
          ),
        ] else if (tab == 2)
          Wrap(
            spacing: 8,
            children: [
              for (final f in FilterPreset.values)
                ChoiceChip(
                  label: Text(f.label),
                  selected: f == preset,
                  onSelected: (_) => setState(() => preset = f),
                ),
            ],
          )
        else ...[
          gain('Suara video', volume, (v) => volume = v),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: picking ? null : pickMusic,
                  icon: const Icon(Icons.library_music_outlined),
                  label: Text(
                    track == null ? 'Tambah musik lokal' : 'Ganti musik',
                  ),
                ),
              ),
              if (track != null)
                IconButton(
                  tooltip: 'Hapus musik',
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
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          if (track != null) ...[
            interval(
              'Musik',
              track!,
              0,
              music!.value.duration.inMilliseconds.toDouble(),
              (v) {
                final len = music!.value.duration.inMilliseconds.toDouble();
                if (v.start != track!.start) {
                  track = RangeValues(
                    v.start,
                    math.min(len, v.start + track!.end - track!.start),
                  );
                } else {
                  track = RangeValues(
                    math.max(0.0, v.end - duration).clamp(track!.start, v.end),
                    v.end,
                  );
                }
              },
              audio: true,
            ),
            Text(
              'Maksimal ${time(duration)}. Geser awal untuk memindahkan bagian musik.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            gain('Musik', songVolume, (v) => songVolume = v),
          ],
          if (volume > 100 || (music != null && songVolume > 100))
            const Text(
              'Pratinjau menyesuaikan rasio suara. Penguatan dan pembatas puncak diterapkan saat ekspor.',
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = trim;
    final changed =
        r != null &&
        (r.start > 0 ||
            r.end < total ||
            cut != null ||
            volume != 100 ||
            music != null ||
            preset != FilterPreset.asli ||
            values.any((v) => v != 0));
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit video'),
          actions: [
            TextButton(
              onPressed: changed && !saving && !picking ? save : null,
              child: Text(saving ? 'Mengekspor…' : 'Simpan salinan'),
            ),
          ],
        ),
        body: SafeArea(
          child: failed
              ? const Center(child: Text('Video tidak dapat dibuka.'))
              : r == null
              ? const Center(child: CircularProgressIndicator())
              : AbsorbPointer(
                  absorbing: saving,
                  child: Column(
                    children: [
                      if (saving) const LinearProgressIndicator(),
                      Expanded(
                        child: ColoredBox(
                          color: Colors.black,
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: player.value.aspectRatio,
                              child: ColorFiltered(
                                colorFilter: ColorFilter.matrix(matrix),
                                child: VideoPlayer(player),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Putar pilihan',
                            onPressed: play,
                            icon: ValueListenableBuilder(
                              valueListenable: player,
                              builder: (_, v, _) => Icon(
                                v.isPlaying ? Icons.pause : Icons.play_arrow,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text('Durasi hasil   ${time(duration)}'),
                        ],
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * .35,
                        ),
                        child: SingleChildScrollView(
                          key: ValueKey(tab),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: controls(),
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (var i = 0; i < 4; i++)
                              Padding(
                                padding: const EdgeInsets.all(4),
                                child: ChoiceChip(
                                  showCheckmark: false,
                                  label: Text(
                                    [
                                      'Potong',
                                      'Sesuaikan',
                                      'Filter',
                                      'Audio',
                                    ][i],
                                  ),
                                  selected: tab == i,
                                  onSelected: (_) => setState(() => tab = i),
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
    );
  }
}
