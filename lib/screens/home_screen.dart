import 'dart:async';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import '../widgets/gallery_list.dart';
import '../widgets/media_viewer_screen.dart';
import '../widgets/share_bottom_sheet.dart';
import 'settings_screen.dart';

enum _GalleryTab { galeri, video, album }

const String _favoritesAlbum = '__favorit__';

typedef _Filtered = ({List<MediaItem> items, List<AlbumGroup> albums});

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.backend, required this.settings});

  final GalleryBackend backend;
  final AppSettings settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final DateFormat _dayFmt = DateFormat('EEE, d MMM yyyy', 'id_ID');
  final DateFormat _monthFmt = DateFormat('MMMM yyyy', 'id_ID');

  AppSettings get s => widget.settings;

  List<MediaItem> _all = const [];
  bool _allowed = false;
  bool _full = false;
  int _sdkInt = 35;
  bool _busy = true;

  _GalleryTab _tab = _GalleryTab.galeri;
  String _album = '';
  bool _searching = false;
  String _query = '';
  final Set<String> _picked = {};

  ShareSession _session = const ShareSession();
  late bool _editMode = widget.settings.manageDefault;
  bool _starting = false;
  bool _sheetOpen = false;
  StateSetter? _sheetSetState;

  int _loadVersion = 0;
  Timer? _sessionTimer;
  Timer? _startTimer;

  // Caches so selection toggles don't re-filter / re-group thousands of items.
  (int, _GalleryTab, String, String, int)? _filterKey;
  _Filtered? _filtered;
  (Object, int)? _rowsKey;
  List<GalleryRow>? _rowsCache;

  bool get _isAlbumOverview => _tab == _GalleryTab.album && _album.isEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    s.addListener(_onSettings);
    _loadMedia();
    _pollSession();
    _scheduleSessionTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    s.removeListener(_onSettings);
    _sessionTimer?.cancel();
    _startTimer?.cancel();
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSettings() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadMedia();
      _pollSession();
    }
  }

  void _scheduleSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(
      Duration(milliseconds: _sheetOpen ? 600 : 3500),
      (_) => _pollSession(),
    );
  }

  Future<void> _loadMedia() async {
    final seq = ++_loadVersion;
    try {
      final snap = await widget.backend.read();
      if (!mounted || seq != _loadVersion) return;
      setState(() {
        _all = snap.items;
        _allowed = snap.allowed;
        _full = snap.full;
        _sdkInt = snap.sdkInt;
        final ids = snap.items.map((e) => e.id).toSet();
        _picked.retainWhere(ids.contains);
        _busy = false;
      });
    } catch (e) {
      if (!mounted || seq != _loadVersion) return;
      setState(() => _busy = false);
      _showMessage('Gagal memuat galeri: $e');
    }
  }

  Future<void> _pollSession() async {
    try {
      final next = await widget.backend.session();
      if (!mounted) return;
      final changed = !_session.sameMeta(next);
      if (changed || (next.isOnline && _starting)) {
        if (next.isOnline) _startTimer?.cancel();
        setState(() {
          _session = next;
          if (next.isOnline) _starting = false;
        });
        _sheetSetState?.call(() {});
      }
    } catch (_) {
      if (mounted && _starting) {
        setState(() => _starting = false);
        _sheetSetState?.call(() {});
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _resetScroll() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _navigate(_GalleryTab tab, {String album = ''}) {
    setState(() {
      _picked.clear();
      _tab = tab;
      _album = album;
      _query = '';
      _searching = false;
      _searchController.clear();
    });
    _resetScroll();
  }

  void _toggleIds(Iterable<String> ids) {
    final list = ids.toList();
    if (list.isEmpty) return;
    setState(() {
      if (list.every(_picked.contains)) {
        _picked.removeAll(list);
      } else {
        _picked.addAll(list);
      }
    });
  }

  void _clearSelection() {
    if (_picked.isEmpty) return;
    setState(() => _picked.clear());
  }

  // ---------- Filtering, sorting, grouping ----------

  _Filtered _filter() {
    final key = (identityHashCode(_all), _tab, _album, _query, s.revision);
    if (_filterKey == key && _filtered != null) return _filtered!;

    final q = _query.trim().toLowerCase();
    final inFavorites = _album == _favoritesAlbum;
    final items = <MediaItem>[];
    final albumMap = <String, AlbumGroup>{};
    MediaItem? favCover;
    var favCount = 0;

    for (final item in _all) {
      if (_tab == _GalleryTab.video && !item.isVideo) continue;
      if (q.isNotEmpty && !'${item.name} ${item.album}'.toLowerCase().contains(q)) {
        continue;
      }
      if (_isAlbumOverview) {
        if (s.isFavorite(item.id)) {
          favCover ??= item;
          favCount++;
        }
        final existing = albumMap[item.album];
        albumMap[item.album] = existing == null
            ? AlbumGroup(path: item.album, name: item.albumName, cover: item, count: 1)
            : AlbumGroup(
                path: existing.path,
                name: existing.name,
                cover: existing.cover,
                count: existing.count + 1,
              );
        continue;
      }
      if (inFavorites) {
        if (!s.isFavorite(item.id)) continue;
      } else if (_album.isNotEmpty && item.album != _album) {
        continue;
      }
      items.add(item);
    }

    switch (s.sort) {
      case SortMode.terbaru:
        break;
      case SortMode.terlama:
        items.sort((a, b) => a.dateMs.compareTo(b.dateMs));
      case SortMode.nama:
        items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case SortMode.terbesar:
        items.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    }

    final groups = <AlbumGroup>[
      if (favCover != null)
        AlbumGroup(
          path: _favoritesAlbum,
          name: 'Favorit',
          cover: favCover,
          count: favCount,
        ),
      ...albumMap.values,
    ];

    _filterKey = key;
    _filtered = (items: items, albums: groups);
    _rowsKey = null;
    return _filtered!;
  }

  List<GalleryRow> _rows(int cols) {
    final f = _filter();
    if (_rowsKey != null && _rowsKey!.$1 == _filterKey && _rowsKey!.$2 == cols) {
      return _rowsCache!;
    }
    final rows = <GalleryRow>[];

    if (_isAlbumOverview) {
      for (var i = 0; i < f.albums.length; i += cols) {
        final end = i + cols > f.albums.length ? f.albums.length : i + cols;
        rows.add(GalleryRow.album(
          indices: List<int>.generate(end - i, (j) => i + j),
          dateMs: f.albums[i].cover.dateMs,
        ));
      }
    } else {
      final grouped = s.sort.byDate && s.group != GroupMode.tanpa;
      final fmt = s.group == GroupMode.bulan ? _monthFmt : _dayFmt;
      Object? currentKey;
      var currentIds = <String>[];
      var currentRow = <int>[];
      var rowDate = 0;

      void flush() {
        if (currentRow.isNotEmpty) {
          rows.add(GalleryRow.media(indices: currentRow, dateMs: rowDate));
          currentRow = <int>[];
        }
      }

      for (var i = 0; i < f.items.length; i++) {
        final item = f.items[i];
        if (grouped) {
          final d = item.date;
          final k = s.group == GroupMode.bulan ? d.year * 100 + d.month : d.year * 10000 + d.month * 100 + d.day;
          if (k != currentKey) {
            flush();
            currentKey = k;
            currentIds = <String>[];
            rows.add(GalleryRow.header(
              label: fmt.format(d),
              ids: currentIds,
              dateMs: item.dateMs,
            ));
          }
          currentIds.add(item.id);
        }
        if (currentRow.isEmpty) rowDate = item.dateMs;
        currentRow.add(i);
        if (currentRow.length == cols) flush();
      }
      flush();
    }

    _rowsKey = (_filterKey!, cols);
    _rowsCache = rows;
    return rows;
  }

  String _labelForRow(GalleryRow row, int index, int total) {
    if (s.sort.byDate) {
      return _monthFmt.format(DateTime.fromMillisecondsSinceEpoch(row.dateMs));
    }
    return '${index + 1} / $total';
  }

  // ---------- Actions ----------

  Future<void> _performAction(String op, List<String> ids) async {
    try {
      await widget.backend.action(op, ids);
      if (op != 'video' && mounted) setState(() => _picked.clear());
    } on PlatformException catch (e) {
      _showMessage(e.message ?? 'Aksi gagal.');
    }
  }

  Future<void> _deletePicked() async {
    final ids = _picked.toList();
    if (ids.isEmpty) return;
    final trash = _sdkInt >= 30;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: Text(trash ? 'Pindahkan ke sampah?' : 'Hapus permanen?'),
        content: Text(
          trash
              ? '${ids.length} item akan dipindahkan ke sampah. Android akan meminta persetujuan Anda.'
              : '${ids.length} item akan dihapus permanen dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(trash ? 'Pindahkan' : 'Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final done = await widget.backend.action(trash ? 'trash' : 'delete', ids);
      if (!mounted) return;
      if (done) {
        s.setFavorites(ids, false);
        setState(() => _picked.clear());
        await _loadMedia();
        _showMessage(trash ? 'Dipindahkan ke sampah.' : 'Dihapus.');
      } else {
        _showMessage('Penghapusan dibatalkan.');
      }
    } on PlatformException catch (e) {
      _showMessage(e.message ?? 'Gagal menghapus.');
    }
  }

  void _favoritePicked() {
    final ids = _picked.toList();
    if (ids.isEmpty) return;
    final allFav = ids.every(s.isFavorite);
    s.setFavorites(ids, !allFav);
    _showMessage(allFav ? 'Dihapus dari favorit.' : 'Ditambahkan ke favorit.');
    setState(() => _picked.clear());
  }

  void _openItem(List<MediaItem> visible, int index) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => MediaViewerScreen(
          items: visible,
          initialIndex: index,
          backend: widget.backend,
          settings: s,
          sdkInt: _sdkInt,
          onChanged: _loadMedia,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          settings: s,
          backend: widget.backend,
          sessionActive: _session.isOnline,
        ),
      ),
    );
  }

  Future<void> _openShareSheet() async {
    _sheetOpen = true;
    _scheduleSessionTimer();
    _pollSession();
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheetCtx) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              _sheetSetState = setModalState;
              return ShareBottomSheet(
                session: _session,
                editMode: _editMode,
                starting: _starting,
                plannedAddress: s.networkMode == ShareNetworkMode.hotspot
                    ? 'Alamat IP Hotspot'
                    : s.mdns
                        ? 'http://${s.hostName}.local'
                        : 'Alamat IP (mDNS dimatikan)',
                onEditChanged: (v) {
                  setState(() => _editMode = v);
                  setModalState(() {});
                },
                onStart: () async {
                  _startTimer?.cancel();
                  setState(() => _starting = true);
                  setModalState(() {});
                  await widget.backend.setServer(
                    start: true,
                    edit: _editMode,
                    host: s.hostName,
                    port: s.port,
                    minutes: s.sessionMinutes,
                    mdns: s.mdns,
                    networkMode: s.networkMode.name,
                  );
                  _startTimer = Timer(const Duration(milliseconds: 6500), () {
                    if (mounted && _starting) {
                      setState(() => _starting = false);
                      _sheetSetState?.call(() {});
                    }
                  });
                },
                onStop: () async {
                  _startTimer?.cancel();
                  await widget.backend.setServer(start: false, edit: false);
                  setState(() {
                    _editMode = s.manageDefault;
                    _starting = false;
                    _session = const ShareSession();
                  });
                  setModalState(() {});
                },
              );
            },
          );
        },
      );
    } finally {
      _sheetSetState = null;
      _sheetOpen = false;
      _scheduleSessionTimer();
    }
  }

  String _albumDisplayName(String path) {
    if (path == _favoritesAlbum) return 'Favorit';
    final parts = path.split('/').where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? 'Album' : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final useRail = MediaQuery.sizeOf(context).width >= 600;
    final filtered = _filter();
    final allSelected = filtered.items.isNotEmpty && _picked.length == filtered.items.length;

    return PopScope(
      canPop: _picked.isEmpty && !_searching && _album.isEmpty && _tab == _GalleryTab.galeri,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_picked.isNotEmpty) {
          _clearSelection();
        } else if (_searching) {
          setState(() {
            _searching = false;
            _query = '';
            _searchController.clear();
          });
        } else if (_album.isNotEmpty) {
          _navigate(_GalleryTab.album);
        } else if (_tab != _GalleryTab.galeri) {
          _navigate(_GalleryTab.galeri);
        }
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Row(
            children: [
              if (useRail)
                NavigationRail(
                  selectedIndex: _tab.index,
                  onDestinationSelected: (i) => _navigate(_GalleryTab.values[i]),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.photo_library_outlined),
                      selectedIcon: Icon(Icons.photo_library_rounded),
                      label: Text('Galeri'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.movie_outlined),
                      selectedIcon: Icon(Icons.movie_rounded),
                      label: Text('Video'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.folder_outlined),
                      selectedIcon: Icon(Icons.folder_rounded),
                      label: Text('Album'),
                    ),
                  ],
                ),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(scheme, textTheme, filtered.items, allSelected),
                    if (!_full && !_busy)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: FilledButton.tonalIcon(
                          onPressed: widget.backend.requestPermission,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(
                            _allowed ? 'Akses terbatas · Atur izin' : 'Izinkan foto dan video',
                          ),
                        ),
                      ),
                    Expanded(
                      child: _busy
                          ? const Center(child: CircularProgressIndicator())
                          : Stack(
                              children: [
                                GalleryList(
                                  controller: _scroll,
                                  backend: widget.backend,
                                  items: filtered.items,
                                  albums: filtered.albums,
                                  isAlbumOverview: _isAlbumOverview,
                                  buildRows: _rows,
                                  tileWidth: s.gridSize.tileWidth,
                                  picked: _picked,
                                  favorites: s.favorites,
                                  showDuration: s.showDuration,
                                  emptyMessage: _query.isNotEmpty
                                      ? 'Tidak ada hasil.'
                                      : _album == _favoritesAlbum
                                          ? 'Belum ada favorit.'
                                          : _allowed
                                              ? 'Belum ada media.'
                                              : 'Pilih akses penuh untuk melihat semua album.',
                                  labelForRow: _labelForRow,
                                  onTapItem: (i) {
                                    if (_picked.isNotEmpty) {
                                      _toggleIds([filtered.items[i].id]);
                                    } else {
                                      _openItem(filtered.items, i);
                                    }
                                  },
                                  onLongPressItem: (id) => _toggleIds([id]),
                                  onToggleIds: _toggleIds,
                                  onOpenAlbum: (path) => _navigate(_GalleryTab.album, album: path),
                                  onRefresh: _loadMedia,
                                ),
                                if (_picked.isNotEmpty && useRail)
                                  Positioned(
                                    bottom: 20,
                                    left: 0,
                                    right: 0,
                                    child: Center(child: _buildSelectionBar(scheme)),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: useRail
            ? null
            : _picked.isNotEmpty
                ? SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: _buildSelectionBar(scheme),
                    ),
                  )
                : NavigationBar(
                    selectedIndex: _tab.index,
                    onDestinationSelected: (i) => _navigate(_GalleryTab.values[i]),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.photo_library_outlined),
                        selectedIcon: Icon(Icons.photo_library_rounded),
                        label: 'Galeri',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.movie_outlined),
                        selectedIcon: Icon(Icons.movie_rounded),
                        label: 'Video',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.folder_outlined),
                        selectedIcon: Icon(Icons.folder_rounded),
                        label: 'Album',
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildSelectionBar(ColorScheme scheme) {
    final allFav = _picked.isNotEmpty && _picked.every(s.isFavorite);
    return Material(
      elevation: 6,
      color: scheme.surfaceContainerHighest,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.tertiary,
                foregroundColor: scheme.onTertiary,
              ),
              onPressed: () => _performAction('send', _picked.toList()),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Bagikan'),
            ),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              tooltip: allFav ? 'Hapus dari favorit' : 'Favoritkan',
              onPressed: _favoritePicked,
              icon: Icon(allFav ? Icons.favorite_rounded : Icons.favorite_border_rounded),
            ),
            const SizedBox(width: 2),
            IconButton.filledTonal(
              tooltip: _sdkInt >= 30 ? 'Sampah' : 'Hapus',
              onPressed: _deletePicked,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    ColorScheme scheme,
    TextTheme textTheme,
    List<MediaItem> visible,
    bool allSelected,
  ) {
    if (_picked.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Tutup pilihan',
              onPressed: _clearSelection,
              icon: const Icon(Icons.close_rounded),
            ),
            Expanded(child: Text('${_picked.length} dipilih', style: textTheme.titleLarge)),
            FilledButton.tonalIcon(
              onPressed: () {
                if (allSelected) {
                  _clearSelection();
                } else {
                  setState(() {
                    _picked
                      ..clear()
                      ..addAll(visible.map((e) => e.id));
                  });
                }
              },
              icon: Icon(allSelected ? Icons.deselect_rounded : Icons.select_all_rounded),
              label: Text(allSelected ? 'Batalkan' : 'Pilih semua'),
            ),
          ],
        ),
      );
    }

    if (_searching) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: SearchBar(
          controller: _searchController,
          autoFocus: true,
          hintText: 'Cari foto atau album',
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: () {
              setState(() {
                _searching = false;
                _query = '';
                _searchController.clear();
              });
              _resetScroll();
            },
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          trailing: [
            if (_query.isNotEmpty)
              IconButton(
                tooltip: 'Kosongkan',
                onPressed: () {
                  setState(() {
                    _query = '';
                    _searchController.clear();
                  });
                  _resetScroll();
                },
                icon: const Icon(Icons.close_rounded),
              ),
          ],
          onChanged: (value) {
            setState(() => _query = value);
            _resetScroll();
          },
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 8),
      child: Row(
        children: [
          if (_album.isNotEmpty)
            IconButton(
              tooltip: 'Kembali',
              onPressed: () => _navigate(_GalleryTab.album),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          Expanded(
            child: Text(
              _album.isNotEmpty ? _albumDisplayName(_album) : 'Gapix',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineMedium,
            ),
          ),
          IconButton(
            tooltip: 'Cari',
            onPressed: () => setState(() => _searching = true),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 2),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _session.isOnline ? scheme.primary : scheme.tertiary,
              foregroundColor: _session.isOnline ? scheme.onPrimary : scheme.onTertiary,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              minimumSize: const Size(0, 44),
            ),
            onPressed: _allowed ? _openShareSheet : null,
            icon: const Icon(Icons.wifi_rounded, size: 20),
            label: Text(_session.isOnline ? 'Aktif' : 'Bagikan'),
          ),
        ],
      ),
    );
  }
}
