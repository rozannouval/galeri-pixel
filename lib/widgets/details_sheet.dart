import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../services/gallery_channel.dart';

Future<void> showMediaDetails(
  BuildContext context, {
  required GalleryBackend backend,
  required MediaItem item,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _DetailsSheet(backend: backend, item: item),
  );
}

class _DetailsSheet extends StatefulWidget {
  const _DetailsSheet({required this.backend, required this.item});

  final GalleryBackend backend;
  final MediaItem item;

  @override
  State<_DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<_DetailsSheet> {
  late final Future<MediaDetails> _future = widget.backend.details(widget.item.id);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) {
        return FutureBuilder<MediaDetails>(
          future: _future,
          builder: (context, snap) {
            final children = <Widget>[
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      widget.item.isVideo
                          ? Icons.movie_outlined
                          : Icons.image_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Detail', style: textTheme.titleLarge),
                        Text(
                          widget.item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ];

            if (snap.connectionState != ConnectionState.done) {
              children.add(const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ));
            } else if (snap.hasError) {
              children.add(Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'Gagal memuat detail: ${snap.error}',
                  style: TextStyle(color: scheme.error),
                ),
              ));
            } else {
              final data = snap.data!;
              if (data.hasGeo) {
                children.add(Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.tonalIcon(
                    onPressed: () => widget.backend.openGeo(data.lat!, data.lon!),
                    icon: const Icon(Icons.place_outlined),
                    label: const Text('Buka lokasi di peta'),
                  ),
                ));
              }
              for (final section in data.sections) {
                children.add(Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                  child: Text(
                    section.title,
                    style: textTheme.labelLarge?.copyWith(color: scheme.primary),
                  ),
                ));
                children.add(
                  Material(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < section.rows.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: scheme.outlineVariant.withValues(alpha: 0.5),
                            ),
                          InkWell(
                            onLongPress: () {
                              Clipboard.setData(
                                ClipboardData(text: section.rows[i].$2),
                              );
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${section.rows[i].$1} disalin.',
                                    ),
                                  ),
                                );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 118,
                                    child: Text(
                                      section.rows[i].$1,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      section.rows[i].$2,
                                      style: textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }
              children.add(Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  'Tahan baris untuk menyalin nilainya.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ));
            }

            return ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: children,
            );
          },
        );
      },
    );
  }
}
