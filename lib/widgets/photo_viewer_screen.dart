import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';

class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({
    super.key,
    required this.items,
    required this.initialIndex,
    required this.backend,
    required this.onShare,
    required this.onPlayVideo,
  });

  final List<MediaItem> items;
  final int initialIndex;
  final GalleryBackend backend;
  final ValueChanged<MediaItem> onShare;
  final ValueChanged<MediaItem> onPlayVideo;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController _pageController;
  late int _index;
  bool _showInfo = false;
  static final DateFormat _dateFmt =
      DateFormat('EEEE, d MMMM yyyy', 'id_ID');

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int next) {
    if (next < 0 || next >= widget.items.length) return;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_index];
    return Scaffold(
      backgroundColor: const Color(0xFF0A0612),
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final entry = widget.items[i];
                if (entry.isVideo) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 420,
                                maxHeight: 420,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image(
                                  image: GapixImageProvider(
                                    backend: widget.backend,
                                    id: entry.id,
                                    size: 640,
                                  ),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => widget.onPlayVideo(entry),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text('Putar ${entry.formattedDuration}'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }
                return _ZoomablePhoto(
                  item: entry,
                  backend: widget.backend,
                );
              },
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xB80A0612), Colors.transparent],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Tutup',
                      color: Colors.white,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Info',
                      color: Colors.white,
                      onPressed: () => setState(() => _showInfo = !_showInfo),
                      icon: Icon(
                        _showInfo
                            ? Icons.info_rounded
                            : Icons.info_outline_rounded,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Bagikan',
                      color: Colors.white,
                      onPressed: () => widget.onShare(item),
                      icon: const Icon(Icons.share_outlined),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xB80A0612), Colors.transparent],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_showInfo)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCC2B1B47),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          [
                            _dateFmt.format(item.date),
                            if (item.formattedSize.isNotEmpty)
                              item.formattedSize,
                            item.album,
                          ].join(' · '),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Sebelumnya',
                          onPressed:
                              _index > 0 ? () => _goTo(_index - 1) : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Text(
                          '${_index + 1} / ${widget.items.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Berikutnya',
                          onPressed: _index < widget.items.length - 1
                              ? () => _goTo(_index + 1)
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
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
    );
  }
}

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({
    required this.item,
    required this.backend,
  });

  final MediaItem item;
  final GalleryBackend backend;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final TransformationController _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.2;
    _transform.value = zoomed
        ? Matrix4.identity()
        : (Matrix4.identity()..scaleByDouble(2.4, 2.4, 1.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        transformationController: _transform,
        minScale: 1.0,
        maxScale: 4.0,
        child: Center(
          child: Image(
            image: GapixImageProvider(
              backend: widget.backend,
              id: widget.item.id,
              full: true,
              size: 2048,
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
    );
  }
}
