import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';

enum CollageLayout { grid, focus, columns, rows }

List<Rect> collageRects(int count, CollageLayout layout) {
  assert(count >= 2 && count <= 9);
  final focus = layout == CollageLayout.focus;
  final n = focus ? count - 1 : count;
  final cols = switch (layout) {
    CollageLayout.columns => n,
    CollageLayout.rows => 1,
    _ => math.sqrt(n).ceil(),
  };
  final rows = (n / cols).ceil();
  final top = focus ? .48 : 0.0;
  final h = (1 - top) / rows;
  return [
    if (focus) Rect.fromLTWH(0, 0, 1, top),
    for (var i = 0; i < n; i++)
      Rect.fromLTWH(
        (i % cols) / math.min(cols, n - (i ~/ cols) * cols),
        top + (i ~/ cols) * h,
        1 / math.min(cols, n - (i ~/ cols) * cols),
        h,
      ),
  ];
}

class CollageScreen extends StatefulWidget {
  const CollageScreen({super.key, required this.items, required this.backend});
  final List<MediaItem> items;
  final GalleryBackend backend;
  @override
  State<CollageScreen> createState() => _CollageScreenState();
}

class _CollageScreenState extends State<CollageScreen> {
  final images = <ui.Image>[];
  CollageLayout layout = CollageLayout.grid;
  double gap = .008, radius = .02, ratio = 1;
  bool busy = false, failed = false;
  Color background = Colors.white;
  int? selected;
  late final offsets = List.filled(widget.items.length, Alignment.center);
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      for (final item in widget.items) {
        final bytes = await widget.backend.file(
          item.id,
          maxSide: widget.items.length > 4 ? 1024 : 1440,
        );
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        codec.dispose();
        if (!mounted) {
          frame.image.dispose();
          return;
        }
        images.add(frame.image);
      }
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    for (final image in images) {
      image.dispose();
    }
    super.dispose();
  }

  _CollagePainter painter() =>
      _CollagePainter(images, layout, radius, gap, background, offsets);
  Future<void> save() async {
    setState(() => busy = true);
    try {
      final size = Size(
        (2048 * math.min(1.0, ratio)).roundToDouble(),
        (2048 * math.min(1.0, 1 / ratio)).roundToDouble(),
      );
      final recorder = ui.PictureRecorder();
      painter().paint(Canvas(recorder), size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      picture.dispose();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await widget.backend.saveEdited({
        'id': widget.items.first.id,
        'collage': data!.buffer.asUint8List(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan kolase. $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = images.length == widget.items.length;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kolase'),
          actions: [
            TextButton(
              onPressed: ready && !busy ? save : null,
              child: Text(busy ? 'Menyimpan…' : 'Simpan salinan'),
            ),
          ],
        ),
        body: SafeArea(
          child: failed
              ? const Center(child: Text('Foto tidak dapat dibuka.'))
              : !ready
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: ratio,
                            child: LayoutBuilder(
                              builder: (_, box) {
                                final cells = collageRects(
                                  images.length,
                                  layout,
                                );
                                Rect rect(Rect r) => Rect.fromLTRB(
                                  r.left * box.maxWidth,
                                  r.top * box.maxHeight,
                                  r.right * box.maxWidth,
                                  r.bottom * box.maxHeight,
                                );
                                return Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CustomPaint(painter: painter()),
                                    for (var i = 0; i < images.length; i++)
                                      Positioned.fromRect(
                                        rect: rect(cells[i]),
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => setState(() {
                                            final j = selected;
                                            if (j == null) {
                                              selected = i;
                                              return;
                                            }
                                            final tmp = images[i];
                                            images[i] = images[j];
                                            images[j] = tmp;
                                            offsets[i] = offsets[j] =
                                                Alignment.center;
                                            selected = null;
                                          }),
                                          onPanUpdate: (d) => setState(() {
                                            final a = offsets[i];
                                            offsets[i] = Alignment(
                                              (a.x -
                                                      d.delta.dx *
                                                          4 /
                                                          box.maxWidth)
                                                  .clamp(-1.0, 1.0),
                                              (a.y -
                                                      d.delta.dy *
                                                          4 /
                                                          box.maxHeight)
                                                  .clamp(-1.0, 1.0),
                                            );
                                          }),
                                          child: selected == i
                                              ? DecoratedBox(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .primary,
                                                      width: 4,
                                                    ),
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * .43,
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          children: [
                            Text(
                              selected == null
                                  ? 'Geser untuk membingkai. Ketuk dua foto untuk menukar.'
                                  : 'Ketuk foto tujuan untuk menukar posisi.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Wrap(
                              spacing: 6,
                              children: [
                                for (final l in CollageLayout.values)
                                  ChoiceChip(
                                    showCheckmark: false,
                                    label: Text(
                                      [
                                        'Grid',
                                        'Sorotan',
                                        'Kolom',
                                        'Baris',
                                      ][l.index],
                                    ),
                                    selected: layout == l,
                                    onSelected: (_) =>
                                        setState(() => layout = l),
                                  ),
                              ],
                            ),
                            Wrap(
                              spacing: 6,
                              children: [
                                for (final e in {
                                  '1:1': 1.0,
                                  '4:5': .8,
                                  '9:16': 9 / 16,
                                  '16:9': 16 / 9,
                                }.entries)
                                  ChoiceChip(
                                    showCheckmark: false,
                                    label: Text(e.key),
                                    selected: ratio == e.value,
                                    onSelected: (_) =>
                                        setState(() => ratio = e.value),
                                  ),
                              ],
                            ),
                            Row(
                              children: [
                                const Text('Jarak'),
                                Expanded(
                                  child: Slider(
                                    value: gap,
                                    max: .036,
                                    onChanged: (v) => setState(() => gap = v),
                                  ),
                                ),
                                const Text('Sudut'),
                                Expanded(
                                  child: Slider(
                                    value: radius,
                                    max: .25,
                                    onChanged: (v) =>
                                        setState(() => radius = v),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final c in [
                                  Colors.white,
                                  Colors.black,
                                  const Color(0xffffe8ce),
                                  const Color(0xffd5d7ff),
                                  const Color(0xffbdebdc),
                                ])
                                  IconButton(
                                    tooltip: 'Latar',
                                    onPressed: () =>
                                        setState(() => background = c),
                                    icon: CircleAvatar(
                                      radius: 15,
                                      backgroundColor: c,
                                      child: c == background
                                          ? Icon(
                                              Icons.check,
                                              size: 18,
                                              color: c == Colors.black
                                                  ? Colors.white
                                                  : Colors.black,
                                            )
                                          : null,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _CollagePainter extends CustomPainter {
  _CollagePainter(
    this.images,
    this.layout,
    this.radius,
    this.gap,
    this.background,
    this.offsets,
  );
  final List<ui.Image> images;
  final List<Alignment> offsets;
  final CollageLayout layout;
  final double radius, gap;
  final Color background;
  @override
  void paint(Canvas canvas, Size size) {
    final cells = collageRects(images.length, layout);
    canvas.drawColor(background, BlendMode.src);
    for (var i = 0; i < images.length; i++) {
      final r = cells[i], image = images[i];
      final dest = Rect.fromLTRB(
        r.left * size.width,
        r.top * size.height,
        r.right * size.width,
        r.bottom * size.height,
      ).deflate(gap * size.shortestSide);
      final input = Size(image.width.toDouble(), image.height.toDouble());
      final src = offsets[i].inscribe(
        applyBoxFit(BoxFit.cover, input, dest.size).source,
        Offset.zero & input,
      );
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          dest,
          Radius.circular(size.shortestSide * radius),
        ),
      );
      canvas.drawImageRect(
        image,
        src,
        dest,
        Paint()..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CollagePainter oldDelegate) => true;
}
