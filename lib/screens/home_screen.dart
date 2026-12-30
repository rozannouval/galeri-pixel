import '../widgets/privacy_blur.dart';
import '../widgets/glass.dart';
import '../widgets/collage_screen.dart';

import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_release.dart';
import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../services/update_checker.dart';
import '../state/app_settings.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/gallery_list.dart';
import '../widgets/gapix_logo.dart';
import '../widgets/github_star_banner.dart';
import '../widgets/media_viewer_screen.dart';
import '../widgets/move_folder_sheet.dart';
import '../widgets/share_bottom_sheet.dart';
import '../widgets/whats_new_sheet.dart';
import 'settings_screen.dart';
import 'trash_screen.dart';

enum _GalleryTab { galeri, foto, video, album }

const String _favoritesAlbum = '__favorit__';

const List<FloatingNavItem> _navItems = [
  FloatingNavItem(
    label: 'Galeri',
    icon: Icons.photo_library_outlined,
    selectedIcon: Icons.photo_library_rounded,
  ),
  FloatingNavItem(
    label: 'Foto',
    icon: Icons.image_outlined,
    selectedIcon: Icons.image_rounded,
  ),
  FloatingNavItem(
    label: 'Video',
    icon: Icons.movie_outlined,
    selectedIcon: Icons.movie_rounded,
  ),
  FloatingNavItem(
    label: 'Album',
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder_rounded,
  ),
];

typedef _Filtered = ({List<MediaItem> items, List<AlbumGroup> albums});

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.backend,
    required this.settings,
    this.checkUpdates = true,
    this.logoKey,
    this.hideNavbarLogo = false,
  });

  final GalleryBackend backend;
  final AppSettings settings;
  final bool checkUpdates;
  final GlobalKey? logoKey;
  final bool hideNavbarLogo;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final List<ScrollController> _scrollControllers = List.generate(
    _GalleryTab.values.length,
    (_) => ScrollController(),
  );
  final TextEditingController _searchController = TextEditingController();
  final DateFormat _dayFmt = DateFormat('EEE, d MMM yyyy', 'id_ID');
  final DateFormat _monthFmt = DateFormat('MMMM yyyy', 'id_ID');
  final DateFormat _shortMonthFmt = DateFormat('MMM yyyy', 'id_ID');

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
  Set<String> _photoIds = {};
  bool _chromeVisible = true;
  double _lastScrollOffset = 0;

  ShareSession _session = const ShareSession();
  late bool _editMode = widget.settings.manageDefault;
  bool _starting = false;
  bool _sheetOpen = false;
  StateSetter? _sheetSetState;

  UpdateInfo? _update;

  int _loadVersion = 0;
  Timer? _sessionTimer;
  Timer? _startTimer;

  // Per-tab filter/row caches so selection toggles never recompute thousands of items.
  final Map<_GalleryTab, (int, String, String, int, _Filtered)> _filterCache =
      {};
  final Map<_GalleryTab, (int, String, String, int, int, List<GalleryRow>)>
  _rowCache = {};

  bool get _isAlbumOverview => _tab == _GalleryTab.album && _album.isEmpty;

  bool get _canSwipeTabs => _picked.isEmpty && !_searching && _album.isEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    s.addListener(_onSettings);
    _loadMedia();
    _pollSession();
    _scheduleSessionTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeShowWhatsNew();
      if (widget.checkUpdates) _checkForUpdates();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    s.removeListener(_onSettings);
    _sessionTimer?.cancel();
    _startTimer?.cancel();
    _pageController.dispose();
    for (final c in _scrollControllers) {
      c.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  void _onSettings() {
    if (_session.isOnline) {
      widget.backend
          .syncSessionMeta(
            lockedIds: s.lockedIds.toList(),
            favoriteIds: s.favorites.toList(),
          )
          .catchError((_) {});
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadMedia();
      _pollSession();
    }
  }

  void _maybeShowWhatsNew() {
    if (s.lastSeenVersion == kAppVersion) return;
    s.markVersionSeen(kAppVersion);
    showWhatsNewSheet(context);
  }

  Future<void> _checkForUpdates() async {
    final info = await UpdateChecker.check(settings: s);
    if (mounted && info != null) {
      setState(() => _update = info);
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
        _photoIds = {
          for (final item in _all)
            if (!item.isVideo) item.id,
        };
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
    final bottomOffset = MediaQuery.paddingOf(context).bottom + 92;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, bottomOffset),
        ),
      );
  }

  void _showChrome() {
    if (!_chromeVisible) setState(() => _chromeVisible = true);
  }

  void _resetScroll(_GalleryTab tab) {
    final c = _scrollControllers[tab.index];
    if (c.hasClients) c.jumpTo(0);
    _lastScrollOffset = 0;
    _showChrome();
  }

  void _navigate(
    _GalleryTab tab, {
    String album = '',
    bool animatePage = true,
  }) {
    final switchingTab = _tab != tab;
    setState(() {
      _picked.clear();
      _tab = tab;
      _album = album;
      _query = '';
      _searching = false;
      _searchController.clear();
      _chromeVisible = true;
    });
    if (switchingTab && _pageController.hasClients) {
      if (animatePage) {
        _pageController.animateToPage(
          tab.index,
          duration: Duration(
            milliseconds:
                290 +
                (tab.index - (_pageController.page ?? 0)).abs().round() * 45,
          ),
          curve: Curves.easeInOutCubic,
        );
      } else {
        _pageController.jumpToPage(tab.index);
      }
    }
    _resetScroll(tab);
  }

  void _onPageChanged(int index) {
    final next = _GalleryTab.values[index];
    if (next == _tab) return;
    setState(() {
      _tab = next;
      _picked.clear();
      _chromeVisible = true;
      _lastScrollOffset = 0;
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_picked.isNotEmpty || _searching) {
      _showChrome();
      return false;
    }
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is ScrollUpdateNotification) {
      final px = notification.metrics.pixels;
      final delta = px - _lastScrollOffset;
      _lastScrollOffset = px;
      if (px <= 24) {
        _showChrome();
      } else if (delta > 12 && _chromeVisible) {
        setState(() => _chromeVisible = false);
      } else if (delta < -10 && !_chromeVisible) {
        setState(() => _chromeVisible = true);
      }
    } else if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.forward &&
          !_chromeVisible) {
        setState(() => _chromeVisible = true);
      }
    }
    return false;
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
      _chromeVisible = true;
    });
  }

  void _clearSelection() {
    if (_picked.isEmpty) return;
    setState(() {
      _picked.clear();
      _chromeVisible = true;
    });
  }

  // ---------- Filtering, sorting, grouping ----------

  List<FolderOption> _folderOptions() {
    final counts = <String, int>{};
    for (final folder in s.customFolders) {
      counts[folder] = 0;
    }
    for (final m in _all) {
      counts[m.album] = (counts[m.album] ?? 0) + 1;
    }
    return [
      for (final e in counts.entries) FolderOption(path: e.key, count: e.value),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  _Filtered _filterFor(_GalleryTab tab) {
    final effectiveAlbum = tab == _GalleryTab.album ? _album : '';
    final cached = _filterCache[tab];
    if (cached != null &&
        cached.$1 == identityHashCode(_all) &&
        cached.$2 == effectiveAlbum &&
        cached.$3 == _query &&
        cached.$4 == s.revision) {
      return cached.$5;
    }

    final q = _query.trim().toLowerCase();
    final isAlbumOverview = tab == _GalleryTab.album && effectiveAlbum.isEmpty;
    final inFavorites = effectiveAlbum == _favoritesAlbum;
    final items = <MediaItem>[];
    final albumMap = <String, AlbumGroup>{};
    var favCount = 0;

    for (final item in _all) {
      if (s.isLocked(item.id)) continue;
      if (tab == _GalleryTab.video && !item.isVideo) continue;
      if (tab == _GalleryTab.foto && item.isVideo) continue;
      if (q.isNotEmpty &&
          !'${item.name} ${item.album}'.toLowerCase().contains(q)) {
        continue;
      }
      if (isAlbumOverview) {
        if (s.isFavorite(item.id)) {
          favCount++;
        }
        final existing = albumMap[item.album];
        albumMap[item.album] = existing == null
            ? AlbumGroup(
                path: item.album,
                name: item.albumName,
                cover: item,
                count: 1,
              )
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
      } else if (effectiveAlbum.isNotEmpty && item.album != effectiveAlbum) {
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
        items.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case SortMode.namaZ:
        items.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
      case SortMode.terbesar:
        items.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
      case SortMode.terkecil:
        items.sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));
    }

    final groups = <AlbumGroup>[
      if (isAlbumOverview)
        AlbumGroup(
          path: _favoritesAlbum,
          name: 'Favorit',
          cover: null,
          count: favCount,
          isFavorite: true,
        ),
      if (isAlbumOverview) ...[
        for (final folder in s.customFolders)
          if (albumMap.containsKey(folder))
            AlbumGroup(
              path: folder,
              name: albumMap[folder]!.name,
              cover: albumMap[folder]!.cover,
              count: albumMap[folder]!.count,
              isCustom: true,
            )
          else if (q.isEmpty ||
              '${_albumDisplayName(folder)} $folder'
                  .toLowerCase()
                  .contains(q))
            AlbumGroup(
              path: folder,
              name: _albumDisplayName(folder),
              cover: null,
              count: 0,
              isCustom: true,
            ),
        for (final entry in albumMap.entries)
          if (!s.customFolders.contains(entry.key)) entry.value,
      ],
    ];

    final result = (items: items, albums: groups);
    _filterCache[tab] = (
      identityHashCode(_all),
      effectiveAlbum,
      _query,
      s.revision,
      result,
    );
    _rowCache.remove(tab);
    return result;
  }

  List<GalleryRow> _rowsFor(_GalleryTab tab, int cols) {
    final effectiveAlbum = tab == _GalleryTab.album ? _album : '';
    final f = _filterFor(tab);
    final cached = _rowCache[tab];
    if (cached != null &&
        cached.$1 == identityHashCode(_all) &&
        cached.$2 == effectiveAlbum &&
        cached.$3 == _query &&
        cached.$4 == s.revision &&
        cached.$5 == cols) {
      return cached.$6;
    }

    final isAlbumOverview = tab == _GalleryTab.album && effectiveAlbum.isEmpty;
    final rows = <GalleryRow>[];

    if (isAlbumOverview) {
      for (var i = 0; i < f.albums.length; i += cols) {
        final end = i + cols > f.albums.length ? f.albums.length : i + cols;
        rows.add(
          GalleryRow.album(
            indices: List<int>.generate(end - i, (j) => i + j),
            dateMs: f.albums[i].cover?.dateMs ?? 0,
          ),
        );
      }
    } else {
      final grouped = s.sort.byDate && s.group != GroupMode.tanpa;
      final useMosaic = s.gridLayout == GridLayout.mosaik && cols >= 3;
      final mosaicSize = 1 + 2 * (cols - 2);
      var mosaicParity = 0;

      String headerLabel(DateTime d) => switch (s.group) {
        GroupMode.hari => _dayFmt.format(d),
        GroupMode.minggu => () {
          final start = DateTime(d.year, d.month, d.day - (d.weekday - 1));
          final end = start.add(const Duration(days: 6));
          if (start.month == end.month && start.year == end.year) {
            return '${start.day}–${end.day} ${_shortMonthFmt.format(end)}';
          }
          return '${start.day} ${_shortMonthFmt.format(start)} – ${end.day} ${_shortMonthFmt.format(end)}';
        }(),
        GroupMode.bulan => _monthFmt.format(d),
        GroupMode.tahun => '${d.year}',
        GroupMode.tanpa => '',
      };

      int groupKey(DateTime d) => switch (s.group) {
        GroupMode.hari => d.year * 10000 + d.month * 100 + d.day,
        GroupMode.minggu => () {
          final start = DateTime(d.year, d.month, d.day - (d.weekday - 1));
          return start.year * 10000 + start.month * 100 + start.day;
        }(),
        GroupMode.bulan => d.year * 100 + d.month,
        GroupMode.tahun => d.year,
        GroupMode.tanpa => 0,
      };

      void emitItems(List<int> bucket) {
        var pos = 0;
        var wantMosaic = true;
        while (pos < bucket.length) {
          final remaining = bucket.length - pos;
          if (useMosaic && wantMosaic && remaining >= mosaicSize) {
            final slice = bucket.sublist(pos, pos + mosaicSize);
            rows.add(
              GalleryRow.mosaic(
                indices: slice,
                bigOnLeft: mosaicParity.isEven,
                dateMs: f.items[slice.first].dateMs,
              ),
            );
            mosaicParity++;
            pos += mosaicSize;
            wantMosaic = false;
          } else {
            final take = remaining < cols ? remaining : cols;
            final slice = bucket.sublist(pos, pos + take);
            rows.add(
              GalleryRow.media(
                indices: slice,
                dateMs: f.items[slice.first].dateMs,
              ),
            );
            pos += take;
            wantMosaic = true;
          }
        }
      }

      if (!grouped) {
        emitItems(List<int>.generate(f.items.length, (i) => i));
      } else {
        Object? currentKey;
        var currentIds = <String>[];
        var currentBucket = <int>[];

        for (var i = 0; i < f.items.length; i++) {
          final item = f.items[i];
          final d = item.date;
          final k = groupKey(d);
          if (k != currentKey) {
            if (currentBucket.isNotEmpty) {
              emitItems(currentBucket);
              currentBucket = <int>[];
            }
            currentKey = k;
            currentIds = <String>[];
            rows.add(
              GalleryRow.header(
                label: headerLabel(d),
                ids: currentIds,
                dateMs: item.dateMs,
              ),
            );
          }
          currentIds.add(item.id);
          currentBucket.add(i);
        }
        if (currentBucket.isNotEmpty) emitItems(currentBucket);
      }
    }

    _rowCache[tab] = (
      identityHashCode(_all),
      effectiveAlbum,
      _query,
      s.revision,
      cols,
      rows,
    );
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
      if (op == 'send' && ids.any(s.isBlurred)) {
        if (!await confirmOriginalPreview(context) || !mounted) return;
      }
      await widget.backend.action(op, ids);
      if (op != 'video' && mounted) setState(() => _picked.clear());
    } on PlatformException catch (e) {
      _showMessage(e.message ?? 'Aksi gagal.');
    }
  }

  Future<void> _movePicked() async {
    final ids = _picked.toList();
    if (ids.isEmpty) return;
    final dest = await showMoveFolderSheet(
      context,
      folders: _folderOptions(),
      itemCount: ids.length,
      currentFolder: _album.isNotEmpty && _album != _favoritesAlbum
          ? _album
          : null,
    );
    if (dest == null || !mounted) return;
    try {
      final ok = await widget.backend.moveItems(ids, dest);
      if (!mounted) return;
      if (ok) {
        s.addCustomFolder(dest);
        setState(() => _picked.clear());
        await _loadMedia();
        _showMessage('Dipindahkan ke $dest');
      } else {
        _showMessage('Pemindahan dibatalkan.');
      }
    } on PlatformException catch (e) {
      _showMessage(e.message ?? 'Gagal memindahkan berkas.');
    }
  }

  Future<void> _createNewFolderDialog() async {
    final controller = TextEditingController();
    String? error;
    final created = await showDialog<String>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (dCtx, setLocal) => AlertDialog(
          title: const Text('Buat folder baru'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Contoh: Liburan',
              prefixText: 'Pictures/',
              errorText: error,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setLocal(() => error = null),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty ||
                    name.startsWith('.') ||
                    name.contains('/') ||
                    name.contains('\\') ||
                    name.contains('..')) {
                  setLocal(() => error = 'Nama folder tidak valid');
                  return;
                }
                Navigator.pop(dCtx, 'Pictures/$name/');
              },
              child: const Text('Buat folder'),
            ),
          ],
        ),
      ),
    );
    if (created == null || !mounted) return;
    s.addCustomFolder(created);
    _showMessage('Folder ${_albumDisplayName(created)} dibuat.');
  }

  Future<void> _addItemsToCurrentFolder() async {
    final dest = _album;
    if (dest.isEmpty || dest == _favoritesAlbum) return;
    final candidates = _all
        .where((m) => !s.isLocked(m.id) && m.album != dest)
        .toList();
    if (candidates.isEmpty) {
      _showMessage('Semua media sudah berada di folder ini.');
      return;
    }
    final chosen = <String>{};
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.68,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (ctx, scroll) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tambah ke ${_albumDisplayName(dest)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton(
                      onPressed: chosen.isEmpty
                          ? null
                          : () => Navigator.pop(ctx, true),
                      child: Text('Pindahkan (${chosen.length})'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scroll,
                  itemCount: candidates.length,
                  itemBuilder: (ctx, i) {
                    final item = candidates[i];
                    final sel = chosen.contains(item.id);
                    return CheckboxListTile(
                      value: sel,
                      onChanged: (_) => setLocal(() {
                        if (sel) {
                          chosen.remove(item.id);
                        } else {
                          chosen.add(item.id);
                        }
                      }),
                      secondary: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 46,
                          height: 46,
                          child: s.isBlurred(item.id)
                              ? PrivacyBlur(id: item.id, backend: widget.backend)
                              : Image(
                                  image: GapixImageProvider(
                                    backend: widget.backend,
                                    id: item.id,
                                    size: 160,
                                  ),
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                ),
                        ),
                      ),
                      title: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(item.albumName),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || chosen.isEmpty || !mounted) return;
    try {
      final ok = await widget.backend.moveItems(chosen.toList(), dest);
      if (!mounted) return;
      if (ok) {
        s.addCustomFolder(dest);
        await _loadMedia();
        _showMessage('${chosen.length} item dipindahkan ke ${_albumDisplayName(dest)}.');
      }
    } on PlatformException catch (e) {
      _showMessage(e.message ?? 'Gagal memindahkan berkas.');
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
    if (ok != true || !mounted) return;
    try {
      final done = await widget.backend.action(trash ? 'trash' : 'delete', ids);
      if (!mounted) return;
      if (done) {
        s.setFavorites(ids, false);
        widget.backend.purgeMotionCache(ids).catchError((_) {});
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

  Future<void> _deleteFolder(AlbumGroup group) async {
    if (group.isFavorite) return;
    final folderIds = _all
        .where((m) => m.album == group.path)
        .map((m) => m.id)
        .toList();
    final trash = _sdkInt >= 30;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: Text('Hapus folder "${group.name}"?'),
        content: Text(
          folderIds.isEmpty
              ? 'Folder kosong ini akan dihapus dari daftar Gapix.'
              : trash
              ? '${folderIds.length} item di dalam folder ini akan dipindahkan ke sampah dan folder dihapus.'
              : '${folderIds.length} item di dalam folder ini akan dihapus permanen.',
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (folderIds.isEmpty) {
      s.removeCustomFolder(group.path);
      if (_album == group.path) {
        _navigate(_GalleryTab.album, animatePage: false);
      }
      _showMessage('Folder "${group.name}" dihapus.');
      return;
    }
    try {
      final done = await widget.backend.action(
        trash ? 'trash' : 'delete',
        folderIds,
      );
      if (!mounted) return;
      if (done) {
        s.setFavorites(folderIds, false);
        s.removeCustomFolder(group.path);
        widget.backend.purgeMotionCache(folderIds).catchError((_) {});
        if (_album == group.path) {
          _navigate(_GalleryTab.album, animatePage: false);
        }
        await _loadMedia();
        _showMessage('Folder "${group.name}" dihapus.');
      } else {
        _showMessage('Penghapusan folder dibatalkan.');
      }
    } on PlatformException catch (e) {
      _showMessage(e.message ?? 'Gagal menghapus folder.');
    }
  }

  Future<void> _lockPicked() async {
    final ids = _picked.toList();
    if (ids.isEmpty) return;
    try {
      final can = await widget.backend.canAuthenticate();
      if (!can) {
        _showMessage(
          'Aktifkan kunci layar atau biometrik di Pengaturan HP untuk menggunakan Brankas.',
        );
        return;
      }
      final ok = await widget.backend.authenticate(
        title: 'Kunci media sensitif',
        subtitle: '${ids.length} item akan disembunyikan di Brankas',
      );
      if (!ok || !mounted) return;
      s.setLocked(ids, true);
      widget.backend.purgeMotionCache(ids).catchError((_) {});
      setState(() => _picked.clear());
      _showMessage('${ids.length} item dipindahkan ke Brankas terkunci.');
    } on PlatformException catch (e) {
      _showMessage(e.message ?? 'Tidak dapat mengunci media.');
    }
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
          folders: _folderOptions(),
          onChanged: _loadMedia,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _openTrash() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TrashScreen(
          backend: widget.backend,
          settings: s,
          onChanged: _loadMedia,
        ),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1073741824) {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    }
    if (bytes >= 1048576) {
      return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    }
    if (bytes > 0) {
      return '${(bytes / 1024).ceil()} KB';
    }
    return '0 B';
  }

  Future<void> _showFolderDetails() async {
    final isFav = _album == _favoritesAlbum;
    final items = _all
        .where(
          (m) =>
              !s.isLocked(m.id) &&
              (isFav ? s.isFavorite(m.id) : m.album == _album),
        )
        .toList();
    final photos = items.where((m) => !m.isVideo).length;
    final videos = items.where((m) => m.isVideo).length;
    final totalSize = items.fold<int>(0, (sum, m) => sum + m.sizeBytes);
    final dates = items.map((m) => m.dateMs).where((d) => d > 0).toList()
      ..sort();
    final range = dates.isEmpty
        ? '—'
        : dates.length == 1
        ? _dayFmt.format(DateTime.fromMillisecondsSinceEpoch(dates.first))
        : '${_dayFmt.format(DateTime.fromMillisecondsSinceEpoch(dates.first))} – ${_dayFmt.format(DateTime.fromMillisecondsSinceEpoch(dates.last))}';

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: !GlassMode.of(context),
      backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
        return GlassPanel(
          sheet: true,
          radius: 28,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                GlassMode.of(ctx) ? 20 : 4,
                24,
                24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Detail folder',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  row(
                    isFav ? Icons.favorite_rounded : Icons.folder_outlined,
                    'Nama folder',
                    _albumDisplayName(_album),
                  ),
                  row(
                    Icons.folder_open_rounded,
                    'Lokasi',
                    isFav ? 'Koleksi Favorit di Gapix' : _album,
                  ),
                  row(
                    Icons.perm_media_outlined,
                    'Jumlah item',
                    '${items.length} item ($photos foto, $videos video)',
                  ),
                  row(
                    Icons.data_usage_rounded,
                    'Total ukuran',
                    _formatBytes(totalSize),
                  ),
                  row(
                    Icons.date_range_rounded,
                    'Rentang tanggal',
                    range,
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        showDragHandle: !GlassMode.of(context),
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
                    lockedIds: s.lockedIds.toList(),
                    favoriteIds: s.favorites.toList(),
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

  String _emptyMessageFor(_GalleryTab tab) {
    if (_query.isNotEmpty) return 'Tidak ada hasil.';
    if (tab == _GalleryTab.album && _album == _favoritesAlbum) {
      return 'Belum ada favorit.';
    }
    if (!_allowed) return 'Pilih akses penuh untuk melihat semua album.';
    return switch (tab) {
      _GalleryTab.foto => 'Belum ada foto.',
      _GalleryTab.video => 'Belum ada video.',
      _ => 'Belum ada media.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final media = MediaQuery.of(context);
    final useRail = media.size.width >= 600;
    final topPad = media.padding.top;
    final bottomPad = media.padding.bottom;
    final activeFiltered = _filterFor(_tab);
    final allSelected =
        activeFiltered.items.isNotEmpty &&
        _picked.length == activeFiltered.items.length;
    final chromeShown =
        _chromeVisible || _picked.isNotEmpty || _searching || _isAlbumOverview;

    return PopScope(
      canPop:
          _picked.isEmpty &&
          !_searching &&
          _album.isEmpty &&
          _tab == _GalleryTab.galeri,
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
          _navigate(_GalleryTab.album, animatePage: false);
        } else if (_tab != _GalleryTab.galeri) {
          _navigate(_GalleryTab.galeri);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: GlassBackdrop(
          child: Row(
            children: [
              if (useRail)
                SafeArea(
                  child: NavigationRail(
                    selectedIndex: _tab.index,
                    onDestinationSelected: (i) =>
                        _navigate(_GalleryTab.values[i]),
                    destinations: [
                      for (final item in _navItems)
                        NavigationRailDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: Text(item.label),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    Column(
                      children: [
                        // Collapsible Top Bar frees screen area while scrolling down.
                        ClipRect(
                          child: AnimatedAlign(
                            alignment: Alignment.topCenter,
                            heightFactor: chromeShown ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeInOutCubic,
                            child: Container(
                              color: GlassMode.of(context)
                                  ? Colors.transparent
                                  : scheme.surface,
                              padding: EdgeInsets.only(top: topPad),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildTopBar(
                                    scheme,
                                    textTheme,
                                    activeFiltered.items,
                                    allSelected,
                                  ),
                                  if (_update != null && !_searching)
                                    IgnorePointer(
                                      ignoring: _picked.isNotEmpty,
                                      child: _buildUpdateBanner(
                                        scheme,
                                        _update!,
                                      ),
                                    ),
                                  if (!_full && !_busy)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        12,
                                        0,
                                        12,
                                        8,
                                      ),
                                      child: FilledButton.tonalIcon(
                                        onPressed:
                                            widget.backend.requestPermission,
                                        icon: const Icon(
                                          Icons.photo_library_outlined,
                                        ),
                                        label: Text(
                                          _allowed
                                              ? 'Akses terbatas · Atur izin'
                                              : 'Izinkan foto dan video',
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _busy
                              ? const Center(child: CircularProgressIndicator())
                              : NotificationListener<ScrollNotification>(
                                  onNotification: _onScrollNotification,
                                  child: PageView.builder(
                                    controller: _pageController,
                                    physics: _canSwipeTabs
                                        ? const PageScrollPhysics()
                                        : const NeverScrollableScrollPhysics(),
                                    itemCount: _GalleryTab.values.length,
                                    onPageChanged: _onPageChanged,
                                    itemBuilder: (context, pageIndex) {
                                      final tab = _GalleryTab.values[pageIndex];
                                      final filtered = _filterFor(tab);
                                      final albumOverview =
                                          tab == _GalleryTab.album &&
                                          _album.isEmpty;
                                      final tabHeader =
                                          _tabHeaderFor(
                                            tab,
                                            filtered,
                                            scheme,
                                            textTheme,
                                          );
                                      return GalleryList(
                                        key: ValueKey('tab-${tab.name}'),
                                        controller:
                                            _scrollControllers[pageIndex],
                                        backend: widget.backend,
                                        items: filtered.items,
                                        albums: filtered.albums,
                                        isAlbumOverview: albumOverview,
                                        folderView: s.folderView,
                                        buildRows: (cols) =>
                                            _rowsFor(tab, cols),
                                        tileWidth: s.gridSize.tileWidth,
                                        picked: _picked,
                                        favorites: s.favorites,
                                        isBlurred: s.isBlurred,
                                        showDuration: s.showDuration,
                                        emptyMessage: _emptyMessageFor(tab),
                                        labelForRow: _labelForRow,
                                        onTapItem: (i) {
                                          if (_picked.isNotEmpty) {
                                            _toggleIds([filtered.items[i].id]);
                                          } else {
                                            _openItem(filtered.items, i);
                                          }
                                        },
                                        onLongPressItem: (id) =>
                                            _toggleIds([id]),
                                        onSelectionChanged: (next) {
                                          setState(() {
                                            _picked
                                              ..clear()
                                              ..addAll(next);
                                            if (_picked.isNotEmpty) {
                                              _chromeVisible = true;
                                            }
                                          });
                                        },
                                        onToggleIds: _toggleIds,
                                        onOpenAlbum: (path) => _navigate(
                                          _GalleryTab.album,
                                          album: path,
                                          animatePage: false,
                                        ),
                                        onRefresh: _loadMedia,
                                        topBanner: tabHeader.$1,
                                        topBannerExtent: tabHeader.$2,
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
                    // Floating bottom navigation bar stays visible on scroll OR selection bar follows theme.
                    if (!useRail || _picked.isNotEmpty)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: bottomPad + 14,
                        child: _picked.isNotEmpty
                            ? Center(child: _buildSelectionBar(scheme))
                            : FloatingNavBar(
                                showLabels: widget.settings.navLabels,
                                glass:
                                    widget.settings.style == VisualStyle.glass,
                                items: _navItems,
                                selectedIndex: _tab.index,
                                pageController: _pageController,
                                onSelect: (i) =>
                                    _navigate(_GalleryTab.values[i]),
                              ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpdateBanner(ColorScheme scheme, UpdateInfo info) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
          child: Row(
            children: [
              Icon(
                Icons.system_update_rounded,
                color: scheme.onPrimaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Gapix ${info.version} tersedia',
                  style: TextStyle(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => widget.backend.openUrl(info.url),
                child: const Text('Unduh'),
              ),
              IconButton(
                tooltip: 'Tutup',
                visualDensity: VisualDensity.compact,
                color: scheme.onPrimaryContainer,
                onPressed: () {
                  s.setDismissedUpdateTag(info.tag);
                  setState(() => _update = null);
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Widget?, double) _tabHeaderFor(
    _GalleryTab tab,
    _Filtered filtered,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    if (_searching) return (null, 0);
    if (tab == _GalleryTab.galeri) {
      if (s.starSeen) return (null, 0);
      return (
        IgnorePointer(
          ignoring: _picked.isNotEmpty,
          child: GitHubStarBanner(
            onOpenGitHub: () async {
              try {
                await widget.backend.openUrl(kRepoUrl);
                await s.hideStar();
              } catch (_) {
                if (mounted) _showMessage('GitHub tidak dapat dibuka.');
              }
            },
          ),
        ),
        GitHubStarBanner.bannerHeight,
      );
    }
    if (tab == _GalleryTab.foto || tab == _GalleryTab.video) {
      final label = tab == _GalleryTab.foto ? 'Foto' : 'Video';
      return (
        SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
            child: Row(
              children: [
                Text(
                  label,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${filtered.items.length} item',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        54,
      );
    }
    if (tab == _GalleryTab.album && _album.isEmpty) {
      return (
        SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Folder',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                if (_sdkInt >= 30) ...[
                  IconButton.filledTonal(
                    tooltip: 'Sampah',
                    onPressed: _openTrash,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                  const SizedBox(width: 6),
                ],
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: _createNewFolderDialog,
                  icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                  label: const Text('Baru'),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  tooltip: s.folderView == FolderViewMode.grid
                      ? 'Tampilan daftar'
                      : 'Tampilan grid',
                  onPressed: () => s.setFolderView(
                    s.folderView == FolderViewMode.grid
                        ? FolderViewMode.daftar
                        : FolderViewMode.grid,
                  ),
                  icon: Icon(
                    s.folderView == FolderViewMode.grid
                        ? Icons.view_list_rounded
                        : Icons.grid_view_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
        60,
      );
    }
    return (null, 0);
  }

  Widget _buildSelectionBar(ColorScheme scheme) {
    final allFav = _picked.isNotEmpty && _picked.every(s.isFavorite);
    final trash = _sdkInt >= 30;
    final photos = _picked.where(_photoIds.contains).toList();
    final restore = photos.isNotEmpty && photos.every(s.isBlurred);
    final glass = widget.settings.style == VisualStyle.glass;
    final dark = scheme.brightness == Brightness.dark;
    final compact =
        MediaQuery.sizeOf(context).width < 390 ||
        MediaQuery.textScalerOf(context).scale(14) > 16;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Bagikan',
            onPressed: () => _performAction('send', _picked.toList()),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: 'Pindahkan ke folder',
            onPressed: _movePicked,
            icon: const Icon(Icons.drive_file_move_outlined),
          ),
          IconButton(
            tooltip: allFav ? 'Hapus dari favorit' : 'Favoritkan',
            onPressed: _favoritePicked,
            icon: Icon(
              allFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Kunci di Brankas',
            onPressed: _lockPicked,
            icon: const Icon(Icons.lock_outline_rounded),
          ),
          if (photos.isNotEmpty)
            IconButton(
              tooltip: restore ? 'Hilangkan buram' : 'Buramkan gambar',
              icon: Icon(
                restore ? Icons.blur_off_rounded : Icons.blur_on_rounded,
              ),
              onPressed: () {
                s.setBlurred(photos, !restore);
                _clearSelection();
                _showMessage(
                  restore
                      ? 'Buram dihilangkan.'
                      : '${photos.length} foto diburamkan di Gapix. Berkas asli dan Share Live tetap jelas.',
                );
              },
            ),
          if (compact)
            IconButton.filled(
              tooltip: trash ? 'Sampah' : 'Hapus',
              style: IconButton.styleFrom(
                backgroundColor: scheme.errorContainer,
                foregroundColor: scheme.onErrorContainer,
              ),
              onPressed: _deletePicked,
              icon: const Icon(Icons.delete_outline_rounded),
            )
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.errorContainer,
                foregroundColor: scheme.onErrorContainer,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: _deletePicked,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(trash ? 'Sampah' : 'Hapus'),
            ),
        ],
      ),
    );
    if (glass) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          boxShadow: dark
              ? const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x220F2447),
                    blurRadius: 28,
                    offset: Offset(0, 10),
                  ),
                  BoxShadow(
                    color: Color(0x0E0F2447),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Material(
              type: MaterialType.transparency,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: dark
                        ? const Color(0x2EFFFFFF)
                        : const Color(0xEBFFFFFF),
                    width: dark ? .9 : 1.2,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: dark
                        ? [
                            Color.alphaBlend(
                              Colors.white10,
                              scheme.surface.withValues(alpha: .72),
                            ),
                            scheme.surfaceContainerHigh.withValues(alpha: .66),
                          ]
                        : const [
                            Color(0xADFFFFFF),
                            Color(0x6EFFFFFF),
                            Color(0x91F2F7FF),
                          ],
                  ),
                ),
                child: row,
              ),
            ),
          ),
        ),
      );
    }
    return Material(
      elevation: 8,
      color: scheme.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: row,
    );
  }

  Widget _buildTopBar(
    ColorScheme scheme,
    TextTheme textTheme,
    List<MediaItem> visible,
    bool allSelected,
  ) {
    if (_picked.isNotEmpty) {
      return SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
          child: Row(
          children: [
            IconButton(
              tooltip: 'Tutup pilihan',
              onPressed: _clearSelection,
              icon: const Icon(Icons.close_rounded),
            ),
            Expanded(
              child: Text(
                '${_picked.length} dipilih',
                style: textTheme.titleLarge,
              ),
            ),
            if (_picked.length >= 2 &&
                _picked.length <= 9 &&
                visible
                        .where((m) => _picked.contains(m.id) && !m.isVideo)
                        .length ==
                    _picked.length)
              FilledButton.tonalIcon(
                onPressed: () async {
                  final photos = visible
                      .where((m) => _picked.contains(m.id))
                      .toList();
                  if (photos.any((photo) => s.isBlurred(photo.id))) {
                    _showMessage('Hilangkan buram sebelum membuat kolase.');
                    return;
                  }
                  final saved = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CollageScreen(items: photos, backend: widget.backend),
                    ),
                  );
                  if (mounted && saved == true) {
                    _clearSelection();
                    await _loadMedia();
                    if (mounted) {
                      _showMessage('Kolase tersimpan di Pictures/Gapix');
                    }
                  }
                },
                icon: const Icon(Icons.dashboard_customize_outlined),
                label: const Text('Kolase'),
              ),
          ],
        ),
        ),
      );
    }

    if (_searching) {
      return SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          child: SearchBar(
          controller: _searchController,
          autoFocus: true,
          hintText: 'Cari foto, video, atau album',
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: () {
              setState(() {
                _searching = false;
                _query = '';
                _searchController.clear();
              });
              _resetScroll(_tab);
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
                  _resetScroll(_tab);
                },
                icon: const Icon(Icons.close_rounded),
              ),
          ],
          onChanged: (value) {
            setState(() => _query = value);
            _resetScroll(_tab);
          },
        ),
        ),
      );
    }

    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        child: Row(
          children: [
            if (_album.isNotEmpty)
              IconButton(
                tooltip: 'Kembali',
                onPressed: () =>
                    _navigate(_GalleryTab.album, animatePage: false),
                icon: const Icon(Icons.arrow_back_rounded),
              )
            else ...[
              Opacity(
                opacity: widget.hideNavbarLogo ? 0.0 : 1.0,
                child: GapixLogo(key: widget.logoKey, size: 40),
              ),
              const SizedBox(width: 9),
            ],
            Expanded(
              child: Text(
                _album.isNotEmpty ? _albumDisplayName(_album) : 'Gapix',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _album.isNotEmpty
                    ? textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      )
                    : textTheme.headlineMedium,
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Cari',
              style: IconButton.styleFrom(
                backgroundColor: scheme.surfaceContainerHigh,
                foregroundColor: scheme.onSurfaceVariant,
              ),
              onPressed: () => setState(() => _searching = true),
              icon: const Icon(Icons.search_rounded),
            ),
            if (_album.isNotEmpty) ...[
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                tooltip: 'Opsi folder',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) {
                  if (value == 'add') {
                    _addItemsToCurrentFolder();
                  } else if (value == 'detail') {
                    _showFolderDetails();
                  } else if (value == 'delete') {
                    final count = _all.where((m) => m.album == _album).length;
                    _deleteFolder(
                      AlbumGroup(
                        path: _album,
                        name: _albumDisplayName(_album),
                        cover: null,
                        count: count,
                        isCustom: s.customFolders.contains(_album),
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  if (_album != _favoritesAlbum)
                    const PopupMenuItem(
                      value: 'add',
                      child: ListTile(
                        leading: Icon(Icons.add_photo_alternate_outlined),
                        title: Text('Tambah item'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'detail',
                    child: ListTile(
                      leading: Icon(Icons.info_outline_rounded),
                      title: Text('Detail folder'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  if (_album != _favoritesAlbum)
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(
                          Icons.delete_outline_rounded,
                          color: scheme.error,
                        ),
                        title: Text(
                          'Hapus folder',
                          style: TextStyle(color: scheme.error),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
            ] else ...[
              const SizedBox(width: 4),
              IconButton.filledTonal(
                tooltip: 'Pengaturan',
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerHigh,
                  foregroundColor: scheme.onSurfaceVariant,
                ),
                onPressed: _openSettings,
                icon: const Icon(Icons.settings_outlined),
              ),
              const SizedBox(width: 6),
              if (MediaQuery.sizeOf(context).width < 370)
                IconButton.filledTonal(
                  tooltip: _session.isOnline ? 'Live aktif' : 'Share Live',
                  onPressed: _allowed ? _openShareSheet : null,
                  icon: Icon(
                    _session.isOnline
                        ? Icons.wifi_tethering_rounded
                        : Icons.sensors_rounded,
                  ),
                )
              else if (GlassMode.of(context))
                GlassPanel(
                  radius: 32,
                  child: TextButton.icon(
                    onPressed: _allowed ? _openShareSheet : null,
                    icon: _session.isOnline
                        ? Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          )
                        : const Icon(Icons.sensors_rounded, size: 19),
                    label: Text(_session.isOnline ? 'Live aktif' : 'Share Live'),
                  ),
                )
              else
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _session.isOnline
                        ? scheme.primary
                        : scheme.tertiary,
                    foregroundColor: _session.isOnline
                        ? scheme.onPrimary
                        : scheme.onTertiary,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(0, 42),
                  ),
                  onPressed: _allowed ? _openShareSheet : null,
                  icon: _session.isOnline
                      ? Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF34D399),
                            shape: BoxShape.circle,
                          ),
                        )
                      : const Icon(Icons.sensors_rounded, size: 19),
                  label: Text(_session.isOnline ? 'Live aktif' : 'Share Live'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
