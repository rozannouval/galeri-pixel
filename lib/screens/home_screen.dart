import 'dart:async';
import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../widgets/cookie_petal_tile.dart';
import '../widgets/photo_viewer_screen.dart';
import '../widgets/share_bottom_sheet.dart';
import '../widgets/timeline_scrubber.dart';

enum _GalleryTab { galeri, video, album }

class _GalleryRowEntry {
  const _GalleryRowEntry.header({
    required this.dateLabel,
    required this.dateMs,
    required this.ids,
  })  : itemIndices = const [],
        isAlbumRow = false;

  const _GalleryRowEntry.mediaRow({
    required this.itemIndices,
    required this.dateMs,
    this.isAlbumRow = false,
  })  : dateLabel = null,
        ids = const [];

  final String? dateLabel;
  final int dateMs;
  final List<String> ids;
  final List<int> itemIndices;
  final bool isAlbumRow;

  bool get isHeader => dateLabel != null;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.backend,
    required this.themeMode,
    required this.onCycleTheme,
  });

  final GalleryBackend backend;
  final ThemeMode themeMode;
  final VoidCallback onCycleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final DateFormat _dayFmt = DateFormat('EEE, d MMM yyyy', 'id_ID');
  final DateFormat _monthFmt = DateFormat('MMMM yyyy', 'id_ID');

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
  bool _editMode = false;
  bool _starting = false;
  bool _sheetOpen = false;
  StateSetter? _sheetSetState;

  int _loadVersion = 0;
  Timer? _sessionTimer;
  Timer? _startTimer;

  bool get _isAlbumOverview => _tab == _GalleryTab.album && _album.isEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadMedia();
    _pollSession();
    _scheduleSessionTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionTimer?.cancel();
    _startTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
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
        _picked.clear();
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
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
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
      final removeAll = list.every(_picked.contains);
      if (removeAll) {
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

  Future<void> _performAction(String op, List<String> ids) async {
    try {
      await widget.backend.action(op, ids);
      if (op != 'video' && mounted) {
        setState(() => _picked.clear());
      }
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  void _openItem(List<MediaItem> visibleItems, int index) {
    final item = visibleItems[index];
    if (item.isVideo) {
      _performAction('video', [item.id]);
      return;
    }
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => PhotoViewerScreen(
          items: visibleItems,
          initialIndex: index,
          backend: widget.backend,
          onShare: (m) => _performAction('send', [m.id]),
          onPlayVideo: (m) => _performAction('video', [m.id]),
        ),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: child,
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
                onEditChanged: (v) {
                  setState(() => _editMode = v);
                  setModalState(() {});
                },
                onStart: () async {
                  _startTimer?.cancel();
                  setState(() => _starting = true);
                  setModalState(() {});
                  await widget.backend.setServer(start: true, edit: _editMode);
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
                    _editMode = false;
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

  ({
    List<MediaItem> visibleItems,
    List<AlbumGroup> albumGroups,
    List<_GalleryRowEntry> rows,
  }) _buildLayout(int cols) {
    final q = _query.trim().toLowerCase();
    final filtered = <MediaItem>[];
    final albumMap = <String, AlbumGroup>{};

    for (final item in _all) {
      if (_album.isNotEmpty && item.album != _album) continue;
      if (_tab == _GalleryTab.video && !item.isVideo) continue;
      if (q.isNotEmpty &&
          !'${item.name} ${item.album}'.toLowerCase().contains(q)) {
        continue;
      }
      if (_isAlbumOverview) {
        final existing = albumMap[item.album];
        if (existing != null) {
          albumMap[item.album] = AlbumGroup(
            path: existing.path,
            name: existing.name,
            cover: existing.cover,
            count: existing.count + 1,
          );
        } else {
          albumMap[item.album] = AlbumGroup(
            path: item.album,
            name: item.albumName,
            cover: item,
            count: 1,
          );
        }
        continue;
      }
      filtered.add(item);
    }

    final rows = <_GalleryRowEntry>[];
    if (_isAlbumOverview) {
      final groups = albumMap.values.toList(growable: false);
      for (var i = 0; i < groups.length; i += cols) {
        final end = math.min(i + cols, groups.length);
        rows.add(
          _GalleryRowEntry.mediaRow(
            itemIndices: List<int>.generate(end - i, (j) => i + j),
            dateMs: groups[i].cover.dateMs,
            isAlbumRow: true,
          ),
        );
      }
      return (visibleItems: filtered, albumGroups: groups, rows: rows);
    }

    String? currentDay;
    List<String> currentIds = [];
    List<int> currentRow = [];
    int currentDateMs = 0;

    void flushRow() {
      if (currentRow.isNotEmpty) {
        rows.add(
          _GalleryRowEntry.mediaRow(
            itemIndices: currentRow,
            dateMs: currentDateMs,
          ),
        );
        currentRow = [];
      }
    }

    for (var i = 0; i < filtered.length; i++) {
      final item = filtered[i];
      final d = _dayFmt.format(item.date);
      if (d != currentDay) {
        flushRow();
        currentDay = d;
        currentDateMs = item.dateMs;
        currentIds = [];
        rows.add(
          _GalleryRowEntry.header(
            dateLabel: d,
            dateMs: item.dateMs,
            ids: currentIds,
          ),
        );
      }
      currentIds.add(item.id);
      currentRow.add(i);
      if (currentRow.length == cols) {
        flushRow();
      }
    }
    flushRow();
    return (visibleItems: filtered, albumGroups: const [], rows: rows);
  }

  IconData _themeIcon() {
    switch (widget.themeMode) {
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
      case ThemeMode.system:
        return Icons.brightness_auto_outlined;
    }
  }

  String _albumDisplayName(String path) {
    final parts = path.split('/').where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? 'Album' : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);
    final useRail = size.width >= 600;
    final gridWidth = useRail ? size.width - 88 : size.width;
    final cols = _isAlbumOverview
        ? (gridWidth >= 720 ? 3 : 2)
        : math.max(3, (gridWidth / 100).floor());
    final layout = _buildLayout(cols);
    final allSelected = layout.visibleItems.isNotEmpty &&
        _picked.length == layout.visibleItems.length;

    return PopScope(
      canPop: _picked.isEmpty &&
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
                  onDestinationSelected: (i) =>
                      _navigate(_GalleryTab.values[i]),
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
                    _buildTopBar(
                      context: context,
                      scheme: scheme,
                      textTheme: textTheme,
                      visibleItems: layout.visibleItems,
                      allSelected: allSelected,
                    ),
                    if (!_full && !_busy)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: FilledButton.tonalIcon(
                          onPressed: widget.backend.requestPermission,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(
                            _allowed
                                ? 'Akses terbatas · Atur izin'
                                : 'Izinkan foto dan video',
                          ),
                        ),
                      ),
                    Expanded(
                      child: _busy
                          ? const Center(child: CircularProgressIndicator())
                          : Stack(
                              children: [
                                RefreshIndicator(
                                  onRefresh: _loadMedia,
                                  child: layout.rows.isEmpty
                                      ? ListView(
                                          children: [
                                            const SizedBox(height: 120),
                                            Icon(
                                              Icons.photo_library_outlined,
                                              size: 52,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              _query.isNotEmpty
                                                  ? 'Tidak ada hasil.'
                                                  : _allowed
                                                      ? 'Belum ada media.'
                                                      : 'Pilih akses penuh untuk melihat semua album.',
                                              textAlign: TextAlign.center,
                                              style: textTheme.bodyLarge
                                                  ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        )
                                      : ListView.builder(
                                          controller: _scrollController,
                                          padding: EdgeInsets.fromLTRB(
                                            _isAlbumOverview ? 12 : 4,
                                            4,
                                            _isAlbumOverview ? 12 : 4,
                                            96,
                                          ),
                                          itemCount: layout.rows.length,
                                          itemBuilder: (context, rowIndex) {
                                            final row = layout.rows[rowIndex];
                                            if (row.isHeader) {
                                              final groupSelected =
                                                  row.ids.isNotEmpty &&
                                                      row.ids.every(
                                                        _picked.contains,
                                                      );
                                              return Semantics(
                                                button: true,
                                                label:
                                                    'Pilih tanggal ${row.dateLabel}',
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  onTap: () =>
                                                      _toggleIds(row.ids),
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 14,
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          row.dateLabel!,
                                                          style: textTheme
                                                              .titleMedium
                                                              ?.copyWith(
                                                            fontFamily: 'serif',
                                                            fontSize: 19,
                                                          ),
                                                        ),
                                                        Icon(
                                                          groupSelected
                                                              ? Icons
                                                                  .check_circle_rounded
                                                              : Icons
                                                                  .check_circle_outline_rounded,
                                                          color: scheme.primary,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }
                                            if (row.isAlbumRow) {
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 12,
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    for (var c = 0;
                                                        c < cols;
                                                        c++) ...[
                                                      if (c > 0)
                                                        const SizedBox(
                                                          width: 12,
                                                        ),
                                                      Expanded(
                                                        child: c <
                                                                row.itemIndices
                                                                    .length
                                                            ? _buildAlbumCard(
                                                                layout
                                                                    .albumGroups[
                                                                  row.itemIndices[
                                                                      c]
                                                                ],
                                                                textTheme,
                                                                scheme,
                                                              )
                                                            : const SizedBox(),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              );
                                            }
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 3,
                                              ),
                                              child: Row(
                                                children: [
                                                  for (var c = 0;
                                                      c < cols;
                                                      c++) ...[
                                                    if (c > 0)
                                                      const SizedBox(width: 3),
                                                    Expanded(
                                                      child: c <
                                                              row.itemIndices
                                                                  .length
                                                          ? AspectRatio(
                                                              aspectRatio: 1,
                                                              child:
                                                                  CookiePetalTile(
                                                                item: layout
                                                                    .visibleItems[
                                                                  row.itemIndices[
                                                                      c]
                                                                ],
                                                                backend: widget
                                                                    .backend,
                                                                marked: _picked
                                                                    .contains(
                                                                  layout
                                                                      .visibleItems[
                                                                    row.itemIndices[
                                                                        c]
                                                                  ]
                                                                      .id,
                                                                ),
                                                                selectionActive:
                                                                    _picked
                                                                        .isNotEmpty,
                                                                onLongPress: () =>
                                                                    _toggleIds([
                                                                  layout
                                                                      .visibleItems[
                                                                    row.itemIndices[
                                                                        c]
                                                                  ]
                                                                      .id,
                                                                ]),
                                                                onTap: () {
                                                                  final idx = row
                                                                          .itemIndices[
                                                                      c];
                                                                  if (_picked
                                                                      .isNotEmpty) {
                                                                    _toggleIds([
                                                                      layout
                                                                          .visibleItems[
                                                                              idx]
                                                                          .id,
                                                                    ]);
                                                                  } else {
                                                                    _openItem(
                                                                      layout
                                                                          .visibleItems,
                                                                      idx,
                                                                    );
                                                                  }
                                                                },
                                                              ),
                                                            )
                                                          : const SizedBox(),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                ),
                                if (layout.rows.isNotEmpty && !_isAlbumOverview)
                                  TimelineScrubber(
                                    controller: _scrollController,
                                    labelForFraction: (f) {
                                      final i = (f * (layout.rows.length - 1))
                                          .round()
                                          .clamp(0, layout.rows.length - 1);
                                      return _monthFmt.format(
                                        DateTime.fromMillisecondsSinceEpoch(
                                          layout.rows[i].dateMs,
                                        ),
                                      );
                                    },
                                  ),
                                if (_picked.isNotEmpty && useRail)
                                  Positioned(
                                    bottom: 20,
                                    left: 0,
                                    right: 0,
                                    child: Center(
                                      child: _buildSelectionBar(scheme),
                                    ),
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
                    onDestinationSelected: (i) =>
                        _navigate(_GalleryTab.values[i]),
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

  Widget _buildAlbumCard(
    AlbumGroup group,
    TextTheme textTheme,
    ColorScheme scheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: CookiePetalTile(
            item: group.cover,
            backend: widget.backend,
            marked: false,
            selectionActive: false,
            borderRadius: 22,
            showDuration: false,
            onTap: () => _navigate(_GalleryTab.album, album: group.path),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
          child: Text(
            '${group.name} · ${group.count}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionBar(ColorScheme scheme) {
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
            if (_sdkInt >= 30) ...[
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: () => _performAction('trash', _picked.toList()),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Sampah'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar({
    required BuildContext context,
    required ColorScheme scheme,
    required TextTheme textTheme,
    required List<MediaItem> visibleItems,
    required bool allSelected,
  }) {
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
            Expanded(
              child: Text(
                '${_picked.length} dipilih',
                style: textTheme.titleLarge,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () {
                if (allSelected) {
                  _clearSelection();
                } else {
                  setState(() {
                    _picked
                      ..clear()
                      ..addAll(visibleItems.map((e) => e.id));
                  });
                }
              },
              icon: Icon(
                allSelected ? Icons.deselect_rounded : Icons.select_all_rounded,
              ),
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
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 8),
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
            tooltip: 'Ubah tema',
            onPressed: widget.onCycleTheme,
            icon: Icon(_themeIcon()),
          ),
          const SizedBox(width: 4),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor:
                  _session.isOnline ? scheme.primary : scheme.tertiary,
              foregroundColor:
                  _session.isOnline ? scheme.onPrimary : scheme.onTertiary,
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
