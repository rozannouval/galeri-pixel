import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import '../widgets/cookie_petal_tile.dart';
import '../widgets/glass.dart';
import '../widgets/media_viewer_screen.dart';

/// Protected vault displaying media hidden from the main gallery and Share Live.
/// Caller must verify biometric / device credential before opening this screen.
class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key, required this.backend, required this.settings});

  final GalleryBackend backend;
  final AppSettings settings;

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  List<MediaItem> _items = const [];
  final Set<String> _picked = {};
  bool _loading = true;
  int _sdkInt = 35;

  @override
  void initState() {
    super.initState();
    widget.backend.setSecureScreen(true).catchError((_) {});
    widget.settings.addListener(_onSettings);
    _load();
  }

  @override
  void dispose() {
    widget.backend.setSecureScreen(false).catchError((_) {});
    widget.settings.removeListener(_onSettings);
    super.dispose();
  }

  void _onSettings() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    try {
      final snap = await widget.backend.read();
      if (!mounted) return;
      final locked = widget.settings.lockedIds;
      final filtered = snap.items.where((m) => locked.contains(m.id)).toList();
      setState(() {
        _items = filtered;
        _sdkInt = snap.sdkInt;
        _picked.retainWhere((id) => locked.contains(id));
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _unlockSelected() {
    final ids = _picked.toList();
    if (ids.isEmpty) return;
    widget.settings.setLocked(ids, false);
    setState(() => _picked.clear());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${ids.length} item dikembalikan ke galeri.')),
      );
  }

  void _openItem(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MediaViewerScreen(
          items: _items,
          initialIndex: index,
          backend: widget.backend,
          settings: widget.settings,
          sdkInt: _sdkInt,
          onChanged: _load,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: Text(
          _picked.isNotEmpty ? '${_picked.length} dipilih' : 'Brankas Terkunci',
        ),
        actions: [
          if (_picked.isNotEmpty)
            FilledButton.tonalIcon(
              onPressed: _unlockSelected,
              icon: const Icon(Icons.lock_open_rounded, size: 18),
              label: const Text('Buka kunci'),
            ),
          if (_picked.isNotEmpty) const SizedBox(width: 8),
        ],
      ),
      body: GlassBackdrop(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 36,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Brankas masih kosong',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pilih foto/video di galeri lalu ketuk ikon gembok, atau pilih '
                        '"Kunci di Brankas" dari menu ⋮ pada penampil media.',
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
            : GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: _items.length,
                itemBuilder: (ctx, i) {
                  final item = _items[i];
                  final marked = _picked.contains(item.id);
                  return CookiePetalTile(
                    item: item,
                    backend: widget.backend,
                    marked: marked,
                    blurred: widget.settings.isBlurred(item.id),
                    selectionActive: _picked.isNotEmpty,
                    favorite: widget.settings.isFavorite(item.id),
                    showDuration: widget.settings.showDuration,
                    onLongPress: () => setState(() {
                      if (marked) {
                        _picked.remove(item.id);
                      } else {
                        _picked.add(item.id);
                      }
                    }),
                    onTap: () {
                      if (_picked.isNotEmpty) {
                        setState(() {
                          if (marked) {
                            _picked.remove(item.id);
                          } else {
                            _picked.add(item.id);
                          }
                        });
                      } else {
                        _openItem(i);
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}
