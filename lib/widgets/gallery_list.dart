import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import '../state/app_settings.dart';
import 'cookie_petal_tile.dart';
import 'privacy_blur.dart';
import 'timeline_scrubber.dart';

enum GalleryRowKind { header, media, mosaic, album }

class GalleryRow {
  const GalleryRow.header({
    required String this.label,
    required this.ids,
    required this.dateMs,
  }) : kind = GalleryRowKind.header,
       indices = const [],
       bigOnLeft = true;

  const GalleryRow.media({required this.indices, required this.dateMs})
    : kind = GalleryRowKind.media,
      label = null,
      ids = const [],
      bigOnLeft = true;

  const GalleryRow.mosaic({
    required this.indices,
    required this.bigOnLeft,
    required this.dateMs,
  }) : kind = GalleryRowKind.mosaic,
       label = null,
       ids = const [];

  const GalleryRow.album({required this.indices, required this.dateMs})
    : kind = GalleryRowKind.album,
      label = null,
      ids = const [],
      bigOnLeft = true;

  final GalleryRowKind kind;
  final String? label;
  final List<String> ids;
  final List<int> indices;
  final bool bigOnLeft;
  final int dateMs;
}

/// Virtualised gallery with exact precomputed row extents and press-and-drag multi-select.
class GalleryList extends StatefulWidget {
  const GalleryList({
    super.key,
    required this.controller,
    required this.backend,
    required this.items,
    required this.albums,
    required this.isAlbumOverview,
    required this.buildRows,
    required this.tileWidth,
    required this.picked,
    required this.favorites,
    required this.isBlurred,
    required this.showDuration,
    required this.emptyMessage,
    required this.labelForRow,
    required this.onTapItem,
    required this.onLongPressItem,
    required this.onToggleIds,
    required this.onOpenAlbum,
    required this.onRefresh,
    this.onDeleteAlbum,
    this.folderView = FolderViewMode.grid,
    this.onSelectionChanged,
    this.topBanner,
    this.topBannerExtent = 0,
  });

  final ScrollController controller;
  final GalleryBackend backend;
  final List<MediaItem> items;
  final List<AlbumGroup> albums;
  final bool isAlbumOverview;
  final FolderViewMode folderView;
  final List<GalleryRow> Function(int cols) buildRows;
  final double tileWidth;
  final Set<String> picked;
  final Set<String> favorites;
  final bool Function(String) isBlurred;
  final bool showDuration;
  final String emptyMessage;
  final String Function(GalleryRow row, int index, int total) labelForRow;
  final void Function(int index) onTapItem;
  final void Function(String id) onLongPressItem;
  final void Function(List<String> ids) onToggleIds;
  final void Function(String path) onOpenAlbum;
  final void Function(AlbumGroup group)? onDeleteAlbum;
  final Future<void> Function() onRefresh;
  final ValueChanged<Set<String>>? onSelectionChanged;
  final Widget? topBanner;
  final double topBannerExtent;

  static const double headerExtent = 52;
  static const double albumLabelExtent = 34;
  static const double albumListExtent = 76;

  @override
  State<GalleryList> createState() => _GalleryListState();
}

class _GalleryListState extends State<GalleryList> {
  int? _dragAnchor;
  bool _dragSelectMode = true;
  Set<String> _dragBasePicked = const {};
  Offset? _lastPointerLocal;
  Timer? _autoScrollTimer;

  // Snapshot of last laid-out grid geometry for exact drag hit-testing.
  List<GalleryRow> _rows = const [];
  List<double> _offsets = const [];
  List<double> _extents = const [];
  int _cols = 3;
  double _side = 100;
  double _hPad = 4;
  double _gap = 3;
  double _viewportH = 600;

  @override
  void dispose() {
    _stopAutoScroll();
    super.dispose();
  }

  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
  }

  int? _hitTestItemIndex(Offset local) {
    if (_rows.isEmpty || !widget.controller.hasClients) return null;
    final contentY = local.dy + widget.controller.offset;
    if (contentY < 0) return null;
    var lo = 0, hi = _rows.length - 1;
    if (contentY < _offsets[0]) return null;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      if (_offsets[mid] <= contentY) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    if (contentY > _offsets[lo] + _extents[lo]) return null;
    final row = _rows[lo];
    if (row.kind == GalleryRowKind.media) {
      final relX = local.dx - _hPad;
      if (relX < 0) return null;
      final col = (relX / (_side + _gap)).floor().clamp(0, _cols - 1);
      if (col >= row.indices.length) {
        return row.indices.isNotEmpty ? row.indices.last : null;
      }
      return row.indices[col];
    }
    if (row.kind == GalleryRowKind.mosaic && row.indices.isNotEmpty) {
      final relX = local.dx - _hPad;
      final relY = contentY - _offsets[lo];
      if (relX < 0) return null;
      final col = (relX / (_side + _gap)).floor().clamp(0, _cols - 1);
      final subRow = relY >= _side + _gap / 2 ? 1 : 0;
      final smallCols = math.max(1, _cols - 2);
      if (row.bigOnLeft) {
        if (col < 2) return row.indices[0];
        final smallIdx = 1 + subRow * smallCols + (col - 2);
        return row.indices[smallIdx.clamp(0, row.indices.length - 1)];
      } else {
        if (col >= _cols - 2) return row.indices[0];
        final smallIdx = 1 + subRow * smallCols + col;
        return row.indices[smallIdx.clamp(0, row.indices.length - 1)];
      }
    }
    return null;
  }

  void _applyDragAt(Offset local) {
    final anchor = _dragAnchor;
    if (anchor == null || widget.onSelectionChanged == null) return;
    final current = _hitTestItemIndex(local);
    if (current == null) return;
    final start = math.min(anchor, current);
    final end = math.max(anchor, current);
    final next = Set<String>.of(_dragBasePicked);
    for (var i = start; i <= end && i < widget.items.length; i++) {
      final id = widget.items[i].id;
      if (_dragSelectMode) {
        next.add(id);
      } else {
        next.remove(id);
      }
    }
    widget.onSelectionChanged!(next);
  }

  void _updateAutoScroll(Offset local) {
    _lastPointerLocal = local;
    const edge = 64.0;
    final inEdge = local.dy < edge || local.dy > _viewportH - edge;
    if (!inEdge) {
      _stopAutoScroll();
      return;
    }
    _autoScrollTimer ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
      final pos = _lastPointerLocal;
      if (!mounted || pos == null || !widget.controller.hasClients) {
        _stopAutoScroll();
        return;
      }
      final maxScroll = widget.controller.position.maxScrollExtent;
      final cur = widget.controller.offset;
      double delta = 0;
      if (pos.dy < edge) {
        delta = -((edge - pos.dy) / edge * 14).clamp(2.0, 14.0);
      } else if (pos.dy > _viewportH - edge) {
        delta = ((pos.dy - (_viewportH - edge)) / edge * 14).clamp(2.0, 14.0);
      }
      if (delta == 0) return;
      final next = (cur + delta).clamp(0.0, maxScroll);
      if (next != cur) {
        widget.controller.jumpTo(next);
        _applyDragAt(pos);
      }
    });
  }

  void _endDrag() {
    _stopAutoScroll();
    _dragAnchor = null;
    _lastPointerLocal = null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        _viewportH = constraints.maxHeight;
        final isListFolder =
            widget.isAlbumOverview &&
            widget.folderView == FolderViewMode.daftar;
        final cols = isListFolder
            ? 1
            : widget.isAlbumOverview
            ? (width >= 720 ? 3 : 2)
            : math.max(3, (width / widget.tileWidth).floor());
        final rows = widget.buildRows(cols);
        final hPad = widget.isAlbumOverview ? 12.0 : 4.0;
        final gap = widget.isAlbumOverview ? 12.0 : 3.0;
        final side = (width - hPad * 2 - gap * (cols - 1)) / cols;

        if (rows.isEmpty) {
          return RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: ListView(
              controller: widget.controller,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                ?widget.topBanner,
                const SizedBox(height: 96),
                Icon(
                  Icons.photo_library_outlined,
                  size: 52,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    widget.emptyMessage,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final hasBanner =
            widget.topBanner != null && widget.topBannerExtent > 0;
        double extentOf(GalleryRow r) => switch (r.kind) {
          GalleryRowKind.header => GalleryList.headerExtent,
          GalleryRowKind.media => side + gap,
          GalleryRowKind.mosaic => side * 2 + gap * 2,
          GalleryRowKind.album => isListFolder
              ? GalleryList.albumListExtent
              : side + GalleryList.albumLabelExtent + 12,
        };
        final extents = List<double>.generate(
          rows.length,
          (i) => extentOf(rows[i]),
        );
        final offsets = List<double>.filled(rows.length, 0);
        var acc = hasBanner ? widget.topBannerExtent : 0.0;
        for (var i = 0; i < rows.length; i++) {
          offsets[i] = acc;
          acc += extents[i];
        }

        _rows = rows;
        _extents = extents;
        _offsets = offsets;
        _cols = cols;
        _side = side;
        _hPad = hPad;
        _gap = gap;

        String labelAt(double offset) {
          var lo = 0, hi = rows.length - 1;
          while (lo < hi) {
            final mid = (lo + hi + 1) ~/ 2;
            if (offsets[mid] <= offset) {
              lo = mid;
            } else {
              hi = mid - 1;
            }
          }
          return widget.labelForRow(rows[lo], lo, rows.length);
        }

        Widget buildRow(BuildContext context, int i) {
          final row = rows[i];
          switch (row.kind) {
            case GalleryRowKind.header:
              final selected =
                  row.ids.isNotEmpty && row.ids.every(widget.picked.contains);
              return Semantics(
                button: true,
                label: 'Pilih tanggal ${row.label}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => widget.onToggleIds(row.ids),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  row.label!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              if (row.ids.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    '${row.ids.length}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.check_circle_outline_rounded,
                          color: scheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            case GalleryRowKind.album:
              if (isListFolder) {
                final group = widget.albums[row.indices[0]];
                return Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 8),
                  child: _AlbumListTile(
                    group: group,
                    blurred:
                        group.cover != null &&
                        widget.isBlurred(group.cover!.id),
                    backend: widget.backend,
                    onTap: widget.onOpenAlbum,
                    onDelete: widget.onDeleteAlbum,
                  ),
                );
              }
              return Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var c = 0; c < cols; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Expanded(
                        child: c < row.indices.length
                            ? _AlbumCard(
                                group: widget.albums[row.indices[c]],
                                blurred:
                                    widget.albums[row.indices[c]].cover !=
                                        null &&
                                    widget.isBlurred(
                                      widget.albums[row.indices[c]].cover!.id,
                                    ),
                                backend: widget.backend,
                                side: side,
                                onTap: widget.onOpenAlbum,
                                onDelete: widget.onDeleteAlbum,
                              )
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              );
            case GalleryRowKind.mosaic:
              final smallCols = math.max(1, cols - 2);
              final bigH = side * 2 + gap;
              final bigTile = Expanded(
                flex: 2,
                child: _tile(row.indices[0], bigH),
              );
              final smallBlock = Expanded(
                flex: smallCols,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var sr = 0; sr < 2; sr++) ...[
                      if (sr > 0) SizedBox(height: gap),
                      Row(
                        children: [
                          for (var sc = 0; sc < smallCols; sc++) ...[
                            if (sc > 0) SizedBox(width: gap),
                            Expanded(
                              child: (1 + sr * smallCols + sc) <
                                      row.indices.length
                                  ? _tile(
                                      row.indices[1 + sr * smallCols + sc],
                                      side,
                                    )
                                  : const SizedBox(),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              );
              return Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, gap),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: row.bigOnLeft
                      ? [bigTile, SizedBox(width: gap), smallBlock]
                      : [smallBlock, SizedBox(width: gap), bigTile],
                ),
              );
            case GalleryRowKind.media:
              return Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, gap),
                child: Row(
                  children: [
                    for (var c = 0; c < cols; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Expanded(
                        child: c < row.indices.length
                            ? _tile(row.indices[c], side)
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              );
          }
        }

        final listView = RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: ListView.builder(
            controller: widget.controller,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: hasBanner ? 0 : 4, bottom: 96),
            itemCount: rows.length + (hasBanner ? 1 : 0),
            itemExtentBuilder: (index, _) => hasBanner && index == 0
                ? widget.topBannerExtent
                : extents[index - (hasBanner ? 1 : 0)],
            itemBuilder: (context, index) => hasBanner && index == 0
                ? widget.topBanner!
                : buildRow(context, index - (hasBanner ? 1 : 0)),
          ),
        );

        return Stack(
          children: [
            !widget.isAlbumOverview && widget.onSelectionChanged != null
                ? GestureDetector(
                    onLongPressStart: (d) {
                      final idx = _hitTestItemIndex(d.localPosition);
                      if (idx == null || idx >= widget.items.length) return;
                      HapticFeedback.mediumImpact();
                      _dragAnchor = idx;
                      _dragBasePicked = Set.of(widget.picked);
                      _dragSelectMode = !widget.picked.contains(
                        widget.items[idx].id,
                      );
                      _applyDragAt(d.localPosition);
                    },
                    onLongPressMoveUpdate: (d) {
                      if (_dragAnchor == null) return;
                      _applyDragAt(d.localPosition);
                      _updateAutoScroll(d.localPosition);
                    },
                    onLongPressEnd: (_) => _endDrag(),
                    onLongPressCancel: _endDrag,
                    child: listView,
                  )
                : listView,
            if (!widget.isAlbumOverview)
              Positioned.fill(
                child: TimelineScrubber(
                  controller: widget.controller,
                  labelForOffset: labelAt,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _tile(int index, double side) {
    final item = widget.items[index];
    return SizedBox(
      height: side,
      child: CookiePetalTile(
        item: item,
        backend: widget.backend,
        marked: widget.picked.contains(item.id),
        blurred: widget.isBlurred(item.id),
        selectionActive: widget.picked.isNotEmpty,
        favorite: widget.favorites.contains(item.id),
        showDuration: widget.showDuration,
        onLongPress: widget.onSelectionChanged != null
            ? null
            : () => widget.onLongPressItem(item.id),
        onTap: () => widget.onTapItem(index),
      ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.group,
    required this.blurred,
    required this.backend,
    required this.side,
    required this.onTap,
    this.onDelete,
  });

  final AlbumGroup group;
  final bool blurred;
  final GalleryBackend backend;
  final double side;
  final void Function(String path) onTap;
  final void Function(AlbumGroup group)? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cover = group.cover;
    final canDelete = !group.isFavorite && onDelete != null;
    Widget thumb;
    if (group.isFavorite) {
      thumb = Material(
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap(group.path),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.tertiaryContainer,
                  scheme.primaryContainer,
                ],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.favorite_rounded,
                size: 46,
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
        ),
      );
    } else if (cover == null) {
      thumb = Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap(group.path),
          onLongPress: canDelete ? () => onDelete!(group) : null,
          child: Center(
            child: Icon(
              Icons.folder_outlined,
              size: 44,
              color: scheme.primary,
            ),
          ),
        ),
      );
    } else {
      thumb = CookiePetalTile(
        item: cover,
        blurred: blurred,
        backend: backend,
        marked: false,
        selectionActive: false,
        borderRadius: 22,
        showDuration: false,
        onTap: () => onTap(group.path),
        onLongPress: canDelete ? () => onDelete!(group) : null,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: side,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              thumb,
              if (canDelete && (group.isCustom || group.count == 0))
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.9,
                    ),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => onDelete!(group),
                      child: Tooltip(
                        message: 'Hapus folder ${group.name}',
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: scheme.error,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: GalleryList.albumLabelExtent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
            child: Text(
              '${group.name} · ${group.count}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AlbumListTile extends StatelessWidget {
  const _AlbumListTile({
    required this.group,
    required this.blurred,
    required this.backend,
    required this.onTap,
    this.onDelete,
  });

  final AlbumGroup group;
  final bool blurred;
  final GalleryBackend backend;
  final void Function(String path) onTap;
  final void Function(AlbumGroup group)? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cover = group.cover;
    final canDelete = !group.isFavorite && onDelete != null;
    Widget leading;
    if (group.isFavorite) {
      leading = Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.tertiaryContainer, scheme.primaryContainer],
          ),
        ),
        child: Icon(
          Icons.favorite_rounded,
          color: scheme.onTertiaryContainer,
          size: 26,
        ),
      );
    } else if (cover == null) {
      leading = Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(Icons.folder_outlined, color: scheme.primary, size: 26),
      );
    } else {
      leading = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 52,
          height: 52,
          child: blurred
              ? PrivacyBlur(id: cover.id, backend: backend)
              : Image(
                  image: GapixImageProvider(
                    backend: backend,
                    id: cover.id,
                    size: 200,
                  ),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
        ),
      );
    }
    return Material(
      color: scheme.surfaceContainerHigh.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onTap(group.path),
        onLongPress: canDelete ? () => onDelete!(group) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${group.count} item',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (canDelete && (group.isCustom || group.count == 0))
                IconButton(
                  tooltip: 'Hapus folder ${group.name}',
                  visualDensity: VisualDensity.compact,
                  color: scheme.error,
                  onPressed: () => onDelete!(group),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
