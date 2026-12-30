import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';
import 'cookie_petal_tile.dart';
import 'timeline_scrubber.dart';

enum GalleryRowKind { header, media, album }

class GalleryRow {
  const GalleryRow.header({
    required String this.label,
    required this.ids,
    required this.dateMs,
  })  : kind = GalleryRowKind.header,
        indices = const [];

  const GalleryRow.media({required this.indices, required this.dateMs})
      : kind = GalleryRowKind.media,
        label = null,
        ids = const [];

  const GalleryRow.album({required this.indices, required this.dateMs})
      : kind = GalleryRowKind.album,
        label = null,
        ids = const [];

  final GalleryRowKind kind;
  final String? label;
  final List<String> ids;
  final List<int> indices;
  final int dateMs;
}

/// Virtualised gallery. Every row has an exact, precomputed height so the
/// scroll extent is stable (no jumping scrollbar) and the fast scroller maps
/// 1:1 to the content.
class GalleryList extends StatelessWidget {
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
    required this.showDuration,
    required this.emptyMessage,
    required this.labelForRow,
    required this.onTapItem,
    required this.onLongPressItem,
    required this.onToggleIds,
    required this.onOpenAlbum,
    required this.onRefresh,
    this.topBanner,
    this.topBannerExtent = 0,
  });

  final ScrollController controller;
  final GalleryBackend backend;
  final List<MediaItem> items;
  final List<AlbumGroup> albums;
  final bool isAlbumOverview;
  final List<GalleryRow> Function(int cols) buildRows;
  final double tileWidth;
  final Set<String> picked;
  final Set<String> favorites;
  final bool showDuration;
  final String emptyMessage;
  final String Function(GalleryRow row, int index, int total) labelForRow;
  final void Function(int index) onTapItem;
  final void Function(String id) onLongPressItem;
  final void Function(List<String> ids) onToggleIds;
  final void Function(String path) onOpenAlbum;
  final Future<void> Function() onRefresh;
  final Widget? topBanner;
  final double topBannerExtent;

  static const double headerExtent = 52;
  static const double albumLabelExtent = 34;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = isAlbumOverview
            ? (width >= 720 ? 3 : 2)
            : math.max(3, (width / tileWidth).floor());
        final rows = buildRows(cols);
        final hPad = isAlbumOverview ? 12.0 : 4.0;
        final gap = isAlbumOverview ? 12.0 : 3.0;
        final side = (width - hPad * 2 - gap * (cols - 1)) / cols;

        if (rows.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              controller: controller,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                ?topBanner,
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
                    emptyMessage,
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

        final hasBanner = topBanner != null && topBannerExtent > 0;
        double extentOf(GalleryRow r) => switch (r.kind) {
              GalleryRowKind.header => headerExtent,
              GalleryRowKind.media => side + gap,
              GalleryRowKind.album => side + albumLabelExtent + 12,
            };
        final extents = List<double>.generate(rows.length, (i) => extentOf(rows[i]));
        final offsets = List<double>.filled(rows.length, 0);
        var acc = hasBanner ? topBannerExtent : 0.0;
        for (var i = 0; i < rows.length; i++) {
          offsets[i] = acc;
          acc += extents[i];
        }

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
          return labelForRow(rows[lo], lo, rows.length);
        }

        Widget buildRow(BuildContext context, int i) {
          final row = rows[i];
          switch (row.kind) {
            case GalleryRowKind.header:
              final selected = row.ids.isNotEmpty && row.ids.every(picked.contains);
              return Semantics(
                button: true,
                label: 'Pilih tanggal ${row.label}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onToggleIds(row.ids),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            row.label!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontFamily: 'serif',
                              fontSize: 19,
                            ),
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
                                group: albums[row.indices[c]],
                                backend: backend,
                                side: side,
                                onTap: onOpenAlbum,
                              )
                            : const SizedBox(),
                      ),
                    ],
                  ],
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

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: onRefresh,
              child: ListView.builder(
                controller: controller,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(top: hasBanner ? 0 : 4, bottom: 96),
                itemCount: rows.length + (hasBanner ? 1 : 0),
                itemExtentBuilder: (index, _) => hasBanner && index == 0
                    ? topBannerExtent
                    : extents[index - (hasBanner ? 1 : 0)],
                itemBuilder: (context, index) => hasBanner && index == 0
                    ? topBanner!
                    : buildRow(context, index - (hasBanner ? 1 : 0)),
              ),
            ),
            if (!isAlbumOverview)
              Positioned.fill(
                child: TimelineScrubber(
                  controller: controller,
                  labelForOffset: labelAt,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _tile(int index, double side) {
    final item = items[index];
    return SizedBox(
      height: side,
      child: CookiePetalTile(
        item: item,
        backend: backend,
        marked: picked.contains(item.id),
        selectionActive: picked.isNotEmpty,
        favorite: favorites.contains(item.id),
        showDuration: showDuration,
        onLongPress: () => onLongPressItem(item.id),
        onTap: () => onTapItem(index),
      ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.group,
    required this.backend,
    required this.side,
    required this.onTap,
  });

  final AlbumGroup group;
  final GalleryBackend backend;
  final double side;
  final void Function(String path) onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: side,
          child: CookiePetalTile(
            item: group.cover,
            backend: backend,
            marked: false,
            selectionActive: false,
            borderRadius: 22,
            showDuration: false,
            onTap: () => onTap(group.path),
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
