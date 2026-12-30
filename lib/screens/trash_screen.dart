import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import '../widgets/cookie_petal_tile.dart';
import '../widgets/glass.dart';

/// Displays Android MediaStore trashed items (Android 11+) and lets users
/// restore them back to the gallery or permanently delete them.
class TrashScreen extends StatefulWidget {
  const TrashScreen({
    super.key,
    required this.backend,
    required this.settings,
    required this.onChanged,
  });

  final GalleryBackend backend;
  final AppSettings settings;
  final VoidCallback onChanged;

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  List<MediaItem> _items = const [];
  final Set<String> _picked = {};
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.backend.readTrash();
      if (!mounted) return;
      final ids = list.map((e) => e.id).toSet();
      setState(() {
        _items = list;
        _picked.retainWhere(ids.contains);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    final bottomOffset = MediaQuery.paddingOf(context).bottom + 90;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, bottomOffset),
        ),
      );
  }

  void _toggle(String id) {
    setState(() {
      if (_picked.contains(id)) {
        _picked.remove(id);
      } else {
        _picked.add(id);
      }
    });
  }

  Future<void> _restore(List<String> ids) async {
    if (ids.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final ok = await widget.backend.restoreTrash(ids);
      if (!mounted) return;
      if (ok) {
        setState(() => _picked.clear());
        await _load();
        widget.onChanged();
        _toast('${ids.length} item dipulihkan ke galeri.');
      } else {
        _toast('Pemulihan dibatalkan.');
      }
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Gagal memulihkan item.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteForever(List<String> ids, {bool all = false}) async {
    if (ids.isEmpty || _busy) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_forever_rounded),
        title: Text(all ? 'Kosongkan sampah?' : 'Hapus permanen?'),
        content: Text(
          all
              ? 'Semua ${ids.length} item di sampah akan dihapus permanen dan tidak bisa dikembalikan.'
              : '${ids.length} item akan dihapus permanen dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.errorContainer,
              foregroundColor: Theme.of(ctx).colorScheme.onErrorContainer,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus permanen'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final done = await widget.backend.deleteForever(ids);
      if (!mounted) return;
      if (done) {
        widget.settings.setFavorites(ids, false);
        widget.backend.purgeMotionCache(ids).catchError((_) {});
        setState(() => _picked.clear());
        await _load();
        widget.onChanged();
        _toast('${ids.length} item dihapus permanen.');
      } else {
        _toast('Penghapusan permanen dibatalkan.');
      }
    } on PlatformException catch (e) {
      _toast(e.message ?? 'Gagal menghapus permanen.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final allSelected = _items.isNotEmpty && _picked.length == _items.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: Text(
          _picked.isNotEmpty ? '${_picked.length} dipilih' : 'Sampah',
        ),
        leading: _picked.isNotEmpty
            ? IconButton(
                tooltip: 'Tutup pilihan',
                onPressed: () => setState(() => _picked.clear()),
                icon: const Icon(Icons.close_rounded),
              )
            : null,
        actions: [
          if (_items.isNotEmpty)
            IconButton(
              tooltip: allSelected ? 'Batalkan semua' : 'Pilih semua',
              onPressed: () => setState(() {
                if (allSelected) {
                  _picked.clear();
                } else {
                  _picked
                    ..clear()
                    ..addAll(_items.map((e) => e.id));
                }
              }),
              icon: Icon(
                allSelected
                    ? Icons.deselect_rounded
                    : Icons.select_all_rounded,
              ),
            ),
          if (_items.isNotEmpty && _picked.isEmpty)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _deleteForever(
                      _items.map((e) => e.id).toList(),
                      all: true,
                    ),
              child: Text(
                'Kosongkan',
                style: TextStyle(color: scheme.error),
              ),
            ),
        ],
      ),
      body: GlassBackdrop(
        child: Stack(
          children: [
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_items.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 36,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Sampah kosong',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Foto dan video yang Anda hapus akan muncul di sini sebelum dihapus permanen oleh Android.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                    child: GlassPanel(
                      radius: 18,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Item di sampah akan dihapus otomatis oleh Android setelah 30 hari.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(6, 0, 6, 96),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 4,
                            mainAxisSpacing: 4,
                          ),
                      itemCount: _items.length,
                      itemBuilder: (ctx, i) {
                        final item = _items[i];
                        return CookiePetalTile(
                          item: item,
                          backend: widget.backend,
                          marked: _picked.contains(item.id),
                          blurred: false,
                          selectionActive: true,
                          favorite: false,
                          showDuration: widget.settings.showDuration,
                          onLongPress: () => _toggle(item.id),
                          onTap: () => _toggle(item.id),
                        );
                      },
                    ),
                  ),
                ],
              ),
            if (_picked.isNotEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: MediaQuery.paddingOf(context).bottom + 18,
                child: Center(
                  child: GlassPanel(
                    radius: 40,
                    fallback: scheme.surfaceContainerHigh,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                              onPressed: _busy
                                  ? null
                                  : () => _restore(_picked.toList()),
                              icon: const Icon(
                                Icons.restore_from_trash_rounded,
                                size: 19,
                              ),
                              label: const Text(
                                'Pulihkan',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: scheme.errorContainer,
                                foregroundColor: scheme.onErrorContainer,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                              onPressed: _busy
                                  ? null
                                  : () => _deleteForever(_picked.toList()),
                              icon: const Icon(
                                Icons.delete_forever_rounded,
                                size: 19,
                              ),
                              label: const Text(
                                'Hapus permanen',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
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
}
