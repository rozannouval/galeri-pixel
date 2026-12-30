import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';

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

class _VideoEditorScreenState extends State<VideoEditorScreen> {
  late final player = VideoPlayerController.contentUri(
    Uri.parse(widget.item.uri),
  );
  RangeValues? range;
  bool movingStart = false;
  bool mute = false, saving = false, failed = false;
  @override
  void initState() {
    super.initState();
    initPlayer();
  }

  Future<void> initPlayer() async {
    try {
      await player.initialize();
      if (!mounted) return;
      final ms = player.value.duration.inMilliseconds.toDouble();
      if (ms <= 0) throw StateError('Durasi tidak tersedia');
      setState(() => range = RangeValues(0, ms));
      player.addListener(stopAtEnd);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  void stopAtEnd() {
    if (player.value.isPlaying &&
        player.value.position.inMilliseconds >= range!.end) {
      player.pause();
    }
  }

  @override
  void dispose() {
    player.removeListener(stopAtEnd);
    player.dispose();
    super.dispose();
  }

  String time(double ms) =>
      '${Duration(milliseconds: ms.round()).toString().split('.').first}.${ms.round() % 1000 ~/ 100}';

  Future<void> save() async {
    final r = range!;
    setState(() => saving = true);
    try {
      await player.pause();
      final result = await widget.backend.saveEdited({
        'id': widget.item.id,
        'startMs': r.start.round(),
        'endMs': r.end.round(),
        'mute': mute,
      });
      if (mounted) Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan video. $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = range;
    final total = player.value.duration.inMilliseconds.toDouble();
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit video'),
          actions: [
            if (saving)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )
            else
              TextButton(
                onPressed: r != null && (mute || r.start > 0 || r.end < total)
                    ? save
                    : null,
                child: const Text('Simpan salinan'),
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
                      Expanded(
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: player.value.aspectRatio,
                            child: VideoPlayer(player),
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * .45,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton.filledTonal(
                                    tooltip: 'Putar pilihan',
                                    onPressed: () async {
                                      if (player.value.isPlaying) {
                                        await player.pause();
                                        return;
                                      }
                                      await player.seekTo(
                                        Duration(milliseconds: r.start.round()),
                                      );
                                      if (mounted) await player.play();
                                    },
                                    icon: ValueListenableBuilder(
                                      valueListenable: player,
                                      builder: (_, v, _) => Icon(
                                        v.isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text('${time(r.start)}  –  ${time(r.end)}'),
                                ],
                              ),
                              RangeSlider(
                                values: r,
                                max: total,
                                onChanged: (next) {
                                  if (next.end.round() <= next.start.round()) {
                                    return;
                                  }
                                  movingStart = next.start != r.start;
                                  player.pause();
                                  setState(() => range = next);
                                },
                                onChangeEnd: (v) => player.seekTo(
                                  Duration(
                                    milliseconds:
                                        (movingStart ? v.start : v.end).round(),
                                  ),
                                ),
                              ),
                              SwitchListTile(
                                title: const Text('Hilangkan audio'),
                                subtitle: const Text(
                                  'Awal potongan mengikuti keyframe sebelumnya. Hasil disimpan sebagai MP4.',
                                ),
                                value: mute,
                                onChanged: (v) {
                                  player.setVolume(v ? 0 : 1);
                                  setState(() => mute = v);
                                },
                              ),
                            ],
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
}
