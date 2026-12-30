import 'privacy_blur.dart';

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import 'details_sheet.dart';
import 'move_folder_sheet.dart';
import 'photo_editor_screen.dart';
import 'video_page.dart';
import 'video_editor_screen.dart';

class MediaViewerScreen extends StatefulWidget {
  const MediaViewerScreen({
    super.key,
    required this.items,
    required this.initialIndex,
    required this.backend,
    required this.settings,
    required this.sdkInt,
    required this.onChanged,
    this.folders = const [],
  });

  final List<MediaItem> items;
  final int initialIndex;
  final GalleryBackend backend;
  final AppSettings settings;
  final int sdkInt;
  final List<FolderOption> folders;

  /// Called after something changed on disk (e.g. a file was deleted).
  final VoidCallback onChanged;

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  late final PageController _pages;
  late List<MediaItem> _items;
  late int _index;
  bool _editing = false;
  Offset? _start;
  int? _finger;
  bool _chrome = true;
  bool _zoomed = false;
  bool _videoFullscreen = false;
  bool _canCopyImage = false;
  double _videoSpeed = 1.0;
  bool _videoLoop = false;

  static const _videoSpeeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.items);
    _index = widget.initialIndex.clamp(0, _items.length - 1);
    _pages = PageController(initialPage: _index);
    _videoLoop = widget.settings.videoLoop;
    widget.backend
        .canCopyImage()
        .then((v) {
          if (mounted) setState(() => _canCopyImage = v);
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  MediaItem get _current => _items[_index];

  void _toast(String message) {
    // Float above the action bar so the snackbar never covers Hapus/Favorit.
    final lift = 84.0 + MediaQuery.paddingOf(context).bottom + 8;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, lift),
        ),
      );
  }

  Future<void> _run(String op) async {
    try {
      final id = _current.id;
      if (widget.settings.isBlurred(id) &&
          !await confirmOriginalPreview(context)) {
        return;
      }
      if (!mounted) return;
      await widget.backend.action(op, [id]);
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Aksi gagal.');
    }
  }

  void _toggleBlur() {
    final id = _current.id;
    final enable = !widget.settings.isBlurred(id);
    widget.settings.setBlurred([id], enable);
    setState(() => _zoomed = false);
    if (enable) {
      _toast('Buram hanya di Gapix. Berkas asli dan Share Live tetap jelas.');
    }
  }

  Future<void> _edit() async {
    if (widget.settings.isBlurred(_current.id)) {
      _toast('Hilangkan buram sebelum mengedit foto.');
      return;
    }
    final item = _current;
    if (item.isVideo) setState(() => _editing = true);
    final saved = await Navigator.of(context).push<SavedMediaResult>(
      MaterialPageRoute<SavedMediaResult>(
        builder: (_) => item.isVideo
            ? VideoEditorScreen(item: item, backend: widget.backend)
            : PhotoEditorScreen(item: _current, backend: widget.backend),
      ),
    );
    if (!mounted) return;
    if (_editing) setState(() => _editing = false);
    if (saved == null) return;
    widget.onChanged();
    _toast('Salinan tersimpan: ${saved.name}');
  }

  void _toggleFavorite() {
    final item = _current;
    widget.settings.toggleFavorite(item.id);
    _toast(
      widget.settings.isFavorite(item.id)
          ? 'Ditambahkan ke favorit.'
          : 'Dihapus dari favorit.',
    );
  }

  Future<void> _delete() async {
    final item = _current;
    final trash = widget.sdkInt >= 30;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: Text(trash ? 'Pindahkan ke sampah?' : 'Hapus permanen?'),
        content: Text(
          trash
              ? '"${item.name}" akan dipindahkan ke sampah. Android akan meminta persetujuan Anda.'
              : '"${item.name}" akan dihapus permanen dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(trash ? 'Pindahkan' : 'Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final ok = await widget.backend.action(trash ? 'trash' : 'delete', [
        item.id,
      ]);
      if (!mounted) return;
      if (!ok) {
        _toast('Penghapusan dibatalkan.');
        return;
      }
      widget.settings.setFavorites([item.id], false);
      widget.onChanged();
      final removedAt = _items.indexWhere((m) => m.id == item.id);
      if (removedAt < 0) return;
      if (_items.length == 1) {
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _items.removeAt(removedAt);
        if (_index >= _items.length) _index = _items.length - 1;
      });
      _pages.jumpToPage(_index);
      _toast(trash ? 'Dipindahkan ke sampah.' : 'Dihapus.');
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Gagal menghapus.');
    }
  }

  Future<void> _moveCurrent() async {
    final item = _current;
    final dest = await showMoveFolderSheet(
      context,
      folders: widget.folders,
      itemCount: 1,
      currentFolder: item.album,
    );
    if (dest == null || !mounted) return;
    try {
      final ok = await widget.backend.moveItems([item.id], dest);
      if (!mounted) return;
      if (ok) {
        widget.onChanged();
        _toast('Dipindahkan ke $dest');
      } else {
        _toast('Pemindahan dibatalkan.');
      }
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Gagal memindahkan berkas.');
    }
  }

  Future<void> _copyToClipboard() async {
    try {
      final id = _current.id;
      if (widget.settings.isBlurred(id) &&
          !await confirmOriginalPreview(context)) {
        return;
      }
      if (!mounted) return;
      final ok = await widget.backend.copyImageToClipboard(id);
      if (!mounted) return;
      _toast(ok ? 'Gambar disalin ke clipboard.' : 'Gagal menyalin gambar.');
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Gagal menyalin gambar.');
    }
  }

  Future<void> _lockCurrent() async {
    final item = _current;
    try {
      final can = await widget.backend.canAuthenticate();
      if (!can) {
        _toast(
          'Aktifkan kunci layar atau biometrik di Pengaturan HP terlebih dahulu.',
        );
        return;
      }
      final ok = await widget.backend.authenticate(
        title: 'Kunci media sensitif',
        subtitle: '"${item.name}" akan disembunyikan di Brankas',
      );
      if (!ok || !mounted) return;
      widget.settings.setLocked([item.id], true);
      widget.onChanged();
      final removedAt = _items.indexWhere((m) => m.id == item.id);
      if (removedAt < 0) return;
      if (_items.length == 1) {
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _items.removeAt(removedAt);
        if (_index >= _items.length) _index = _items.length - 1;
      });
      _pages.jumpToPage(_index);
      _toast('Dipindahkan ke Brankas terkunci.');
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Tidak dapat mengunci media.');
    }
  }

  Future<void> _pickVideoSpeed() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kecepatan putar',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final sp in _videoSpeeds)
                      ChoiceChip(
                        label: Text(
                          '${sp == sp.roundToDouble() ? sp.toInt() : sp}x',
                        ),
                        selected: (_videoSpeed - sp).abs() < 0.01,
                        onSelected: (_) {
                          setState(() => _videoSpeed = sp);
                          setLocal(() {});
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onMenu(String value) {
    switch (value) {
      case 'detail':
        showMediaDetails(context, backend: widget.backend, item: _current);
      case 'video_speed':
        _pickVideoSpeed();
      case 'video_loop':
        setState(() => _videoLoop = !_videoLoop);
        _toast(_videoLoop ? 'Ulangi video diaktifkan.' : 'Ulangi video dimatikan.');
      case 'blur':
        _toggleBlur();
      case 'move':
        _moveCurrent();
      case 'copy_clip':
        _copyToClipboard();
      case 'lock':
        _lockCurrent();
      case 'open_with':
        _run('open_with');
      case 'wallpaper':
        _run('wallpaper');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = _current;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barHeight = item.isVideo && MediaQuery.sizeOf(context).height < 450
        ? 64.0
        : 84.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0612),
      body: Stack(
        children: [
          Listener(
            onPointerDown: (e) {
              if (_finger != null || _zoomed) {
                _start = null;
                return;
              }
              _finger = e.pointer;
              _start = e.position;
            },
            onPointerCancel: (_) {
              _finger = null;
              _start = null;
            },
            onPointerUp: (e) {
              if (_finger != e.pointer) return;
              _finger = null;
              final start = _start;
              _start = null;
              if (start == null || _zoomed) return;
              final delta = start - e.position;
              if (delta.dy > 68 && delta.dy > delta.dx.abs() * 1.6) {
                showMediaDetails(
                  context,
                  backend: widget.backend,
                  item: _current,
                );
              }
            },
            child: PageView.builder(
              controller: _pages,
              itemCount: _items.length,
              physics: _zoomed
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              onPageChanged: (i) => setState(() {
                _index = i;
                _zoomed = false;
                _videoFullscreen = false;
                _videoSpeed = 1.0;
                _chrome = true;
              }),
              itemBuilder: (context, i) {
                final entry = _items[i];
                if (entry.isVideo) {
                  return VideoPage(
                    key: ValueKey('v-${entry.id}'),
                    item: entry,
                    active: i == _index && !_editing,
                    playbackSpeed: _videoSpeed,
                    loopVideo: _videoLoop,
                    backend: widget.backend,
                    settings: widget.settings,
                    chromeVisible: _chrome,
                    controlsBottom: _videoFullscreen
                        ? bottomInset + 10
                        : barHeight + bottomInset + 4,
                    onToggleChrome: () => setState(() => _chrome = !_chrome),
                    onShowChrome: () {
                      if (mounted && !_chrome) setState(() => _chrome = true);
                    },
                    onAutoHide: () {
                      if (mounted && _chrome) setState(() => _chrome = false);
                    },
                    onFullscreenChanged: (fs) {
                      if (mounted) setState(() => _videoFullscreen = fs);
                    },
                    onFrameCaptured: (saved) {
                      widget.onChanged();
                      _toast('Frame resolusi penuh disimpan: ${saved.name}');
                    },
                  );
                }
                if (widget.settings.isBlurred(entry.id)) {
                  return GestureDetector(
                    key: ValueKey('blur-${entry.id}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _chrome = !_chrome),
                    child: PrivacyBlur(
                      id: entry.id,
                      backend: widget.backend,
                      full: true,
                    ),
                  );
                }
                return _ZoomablePhoto(
                  key: ValueKey('p-${entry.id}'),
                  item: entry,
                  active: i == _index && !_editing,
                  backend: widget.backend,
                  onTap: () => setState(() => _chrome = !_chrome),
                  onZoomChanged: (z) {
                    if (i == _index && z != _zoomed) {
                      setState(() => _zoomed = z);
                    }
                  },
                );
              },
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_chrome,
              child: AnimatedOpacity(
                opacity: _chrome ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    4,
                    MediaQuery.paddingOf(context).top + 4,
                    4,
                    16,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xCC0A0612), Colors.transparent],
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${_index + 1} / ${_items.length}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Opsi lainnya',
                        iconColor: Colors.white,
                        icon: const Icon(Icons.more_vert_rounded),
                        onSelected: _onMenu,
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'detail',
                            child: ListTile(
                              leading: Icon(Icons.info_outline_rounded),
                              title: Text('Detail'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          if (item.isVideo) ...[
                            PopupMenuItem(
                              value: 'video_speed',
                              child: ListTile(
                                leading: const Icon(Icons.speed_rounded),
                                title: Text(
                                  'Kecepatan putar (${_videoSpeed == _videoSpeed.roundToDouble() ? _videoSpeed.toInt() : _videoSpeed}x)',
                                ),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            PopupMenuItem(
                              value: 'video_loop',
                              child: ListTile(
                                leading: Icon(
                                  _videoLoop
                                      ? Icons.repeat_one_rounded
                                      : Icons.repeat_rounded,
                                ),
                                title: Text(
                                  _videoLoop
                                      ? 'Ulangi video (Aktif)'
                                      : 'Ulangi video',
                                ),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                          if (!item.isVideo)
                            PopupMenuItem(
                              value: 'blur',
                              child: ListTile(
                                leading: Icon(
                                  widget.settings.isBlurred(item.id)
                                      ? Icons.blur_off_rounded
                                      : Icons.blur_on_rounded,
                                ),
                                title: Text(
                                  widget.settings.isBlurred(item.id)
                                      ? 'Perjelas foto'
                                      : 'Buramkan foto',
                                ),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          const PopupMenuItem(
                            value: 'move',
                            child: ListTile(
                              leading: Icon(Icons.drive_file_move_outlined),
                              title: Text('Pindahkan ke folder…'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          if (!item.isVideo && _canCopyImage)
                            const PopupMenuItem(
                              value: 'copy_clip',
                              child: ListTile(
                                leading: Icon(Icons.copy_rounded),
                                title: Text('Salin ke clipboard'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          PopupMenuItem(
                            value: 'lock',
                            child: ListTile(
                              leading: Icon(
                                widget.settings.isLocked(item.id)
                                    ? Icons.lock_open_rounded
                                    : Icons.lock_outline_rounded,
                              ),
                              title: Text(
                                widget.settings.isLocked(item.id)
                                    ? 'Buka kunci dari Brankas'
                                    : 'Kunci di Brankas',
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'open_with',
                            child: ListTile(
                              leading: Icon(Icons.open_in_new_rounded),
                              title: Text('Buka dengan…'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          if (!item.isVideo)
                            const PopupMenuItem(
                              value: 'wallpaper',
                              child: ListTile(
                                leading: Icon(Icons.wallpaper_rounded),
                                title: Text('Jadikan wallpaper'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!_videoFullscreen)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: !_chrome,
                child: AnimatedOpacity(
                  opacity: _chrome ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    height: barHeight + bottomInset,
                    padding: EdgeInsets.only(bottom: bottomInset),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xE60A0612), Colors.transparent],
                      ),
                    ),
                    child: ListenableBuilder(
                      listenable: widget.settings,
                      builder: (context, _) {
                        final fav = widget.settings.isFavorite(item.id);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ViewerAction(
                              icon: Icons.share_outlined,
                              label: 'Bagikan',
                              onTap: () => _run('send'),
                            ),
                            _ViewerAction(
                              icon: Icons.edit_outlined,
                              label: 'Edit',
                              onTap: _edit,
                            ),
                            _ViewerAction(
                              icon: fav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              label: 'Favorit',
                              color: fav ? scheme.tertiary : Colors.white,
                              onTap: _toggleFavorite,
                            ),
                            _ViewerAction(
                              icon: Icons.delete_outline_rounded,
                              label: 'Hapus',
                              onTap: _delete,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ViewerAction extends StatelessWidget {
  const _ViewerAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Semantics(
          button: true,
          label: label,
          child: SizedBox(
            width: 86,
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 26),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({
    super.key,
    required this.item,
    required this.active,
    required this.backend,
    required this.onTap,
    required this.onZoomChanged,
  });

  final MediaItem item;
  final bool active;
  final GalleryBackend backend;
  final VoidCallback onTap;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final TransformationController _transform = TransformationController();
  bool _zoomed = false;
  String? _motionPath;
  VideoPlayerController? _motionCtrl;
  bool _playingMotion = false;
  bool _autoPlayedOnce = false;
  bool _loadingMotion = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransform);
    if (!widget.item.isVideo && !widget.item.isAnimatedFormat) {
      widget.backend
          .extractMotionVideo(widget.item.id)
          .then((path) {
            if (!mounted || path == null || path.isEmpty) return;
            setState(() => _motionPath = path);
            if (widget.active && !_autoPlayedOnce) {
              _autoPlayedOnce = true;
              _playMotionOnce();
            }
          })
          .catchError((_) {});
    }
  }

  @override
  void didUpdateWidget(covariant _ZoomablePhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active &&
        !oldWidget.active &&
        _motionPath != null &&
        !_autoPlayedOnce) {
      _autoPlayedOnce = true;
      _playMotionOnce();
    } else if (!widget.active && _playingMotion) {
      _stopMotion();
    }
  }

  void _onTransform() {
    final z = _transform.value.getMaxScaleOnAxis() > 1.02;
    if (z != _zoomed) {
      setState(() => _zoomed = z);
      widget.onZoomChanged(z);
    }
  }

  void _onMotionChanged() {
    final c = _motionCtrl;
    if (c == null || !_playingMotion) return;
    final v = c.value;
    if (v.isInitialized &&
        v.duration > Duration.zero &&
        !v.isPlaying &&
        (v.isCompleted ||
            v.position >= v.duration - const Duration(milliseconds: 120))) {
      _stopMotion();
    }
  }

  Future<void> _stopMotion() async {
    final c = _motionCtrl;
    if (_playingMotion && mounted) {
      setState(() => _playingMotion = false);
    }
    try {
      await c?.pause();
      await c?.seekTo(Duration.zero);
    } catch (_) {}
  }

  Future<void> _playMotionOnce() async {
    final path = _motionPath;
    if (path == null || _loadingMotion) return;
    _loadingMotion = true;
    try {
      if (_motionCtrl == null) {
        final ctrl = VideoPlayerController.file(File(path));
        await ctrl.initialize();
        await ctrl.setLooping(false);
        ctrl.addListener(_onMotionChanged);
        if (!mounted) {
          ctrl.removeListener(_onMotionChanged);
          await ctrl.dispose();
          return;
        }
        _motionCtrl = ctrl;
      }
      final ctrl = _motionCtrl!;
      if (!widget.active) return;
      await ctrl.seekTo(Duration.zero);
      await ctrl.play();
      if (mounted) setState(() => _playingMotion = true);
    } catch (_) {
      if (mounted) setState(() => _playingMotion = false);
    } finally {
      _loadingMotion = false;
    }
  }

  Future<void> _toggleMotion() async {
    if (_playingMotion) {
      await _stopMotion();
    } else {
      await _playMotionOnce();
    }
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _transform.dispose();
    _motionCtrl?.removeListener(_onMotionChanged);
    _motionCtrl?.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    _transform.value = _zoomed
        ? Matrix4.identity()
        : (Matrix4.identity()..scaleByDouble(2.4, 2.4, 1.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final rawFormat = widget.item.isAnimatedFormat;
    final motionReady = _motionCtrl != null && _motionCtrl!.value.isInitialized;
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: widget.onTap,
          onDoubleTap: _toggleZoom,
          onLongPressStart: _motionPath != null
              ? (_) {
                  if (!_playingMotion) _playMotionOnce();
                }
              : null,
          onLongPressEnd: _motionPath != null
              ? (_) {
                  if (_playingMotion) _stopMotion();
                }
              : null,
          child: InteractiveViewer(
            transformationController: _transform,
            minScale: 1.0,
            maxScale: 5.0,
            panEnabled: _zoomed,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image(
                    image: GapixImageProvider(
                      backend: widget.backend,
                      id: widget.item.id,
                      full: true,
                      size: 2048,
                      raw: rawFormat,
                    ),
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    frameBuilder: (context, child, frame, sync) {
                      if (frame != null || sync) return child;
                      return Image(
                        image: GapixImageProvider(
                          backend: widget.backend,
                          id: widget.item.id,
                          size: 400,
                        ),
                        fit: BoxFit.contain,
                      );
                    },
                    errorBuilder: (_, _, _) => Image(
                      image: GapixImageProvider(
                        backend: widget.backend,
                        id: widget.item.id,
                        size: 400,
                      ),
                      fit: BoxFit.contain,
                    ),
                  ),
                  if (motionReady)
                    IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _playingMotion ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: AspectRatio(
                          aspectRatio: _motionCtrl!.value.aspectRatio,
                          child: VideoPlayer(_motionCtrl!),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_motionPath != null || widget.item.isGif)
          Positioned(
            right: 16,
            top: MediaQuery.paddingOf(context).top + 64,
            child: Material(
              color: _playingMotion
                  ? Colors.white
                  : Colors.black.withValues(alpha: 0.62),
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _motionPath != null ? _toggleMotion : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _motionPath != null
                            ? (_playingMotion
                                  ? Icons.motion_photos_pause_rounded
                                  : Icons.motion_photos_on_rounded)
                            : Icons.gif_box_outlined,
                        size: 16,
                        color: _playingMotion ? Colors.black : Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _motionPath != null
                            ? (_playingMotion ? 'LIVE · Putar' : 'LIVE')
                            : 'GIF',
                        style: TextStyle(
                          color: _playingMotion ? Colors.black : Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
