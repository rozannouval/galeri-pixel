import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';

abstract class GalleryBackend {
  Future<GallerySnapshot> read();
  Future<Uint8List> thumb(String id, {int side = 400});
  Future<Uint8List> file(String id, {int maxSide = 2048});
  Future<void> requestPermission();
  Future<void> setServer({required bool start, required bool edit});
  Future<ShareSession> session();
  Future<void> action(String op, List<String> ids);
}

class MethodChannelGalleryBackend implements GalleryBackend {
  MethodChannelGalleryBackend([MethodChannel? channel])
      : _channel = channel ?? const MethodChannel('id.localgallery.lan/gallery');

  final MethodChannel _channel;

  @override
  Future<GallerySnapshot> read() async {
    final raw = await _channel.invokeMethod<String>('read');
    if (raw == null || raw.isEmpty) {
      return const GallerySnapshot(items: [], allowed: false, full: false);
    }
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return GallerySnapshot.fromJson(decoded);
  }

  @override
  Future<Uint8List> thumb(String id, {int side = 400}) async {
    final bytes = await _channel.invokeMethod<Uint8List>('thumb', {
      'id': id,
      'side': side,
    });
    if (bytes == null || bytes.isEmpty) {
      throw StateError('Thumbnail kosong untuk $id');
    }
    return bytes;
  }

  @override
  Future<Uint8List> file(String id, {int maxSide = 2048}) async {
    final bytes = await _channel.invokeMethod<Uint8List>('file', {
      'id': id,
      'maxSide': maxSide,
    });
    if (bytes == null || bytes.isEmpty) {
      throw StateError('Berkas kosong untuk $id');
    }
    return bytes;
  }

  @override
  Future<void> requestPermission() async {
    await _channel.invokeMethod<void>('permission');
  }

  @override
  Future<void> setServer({required bool start, required bool edit}) async {
    await _channel.invokeMethod<void>('server', {
      'start': start,
      'edit': edit,
    });
  }

  @override
  Future<ShareSession> session() async {
    final raw = await _channel.invokeMethod<String>('session');
    if (raw == null || raw.isEmpty) return const ShareSession();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return ShareSession.fromJson(decoded);
  }

  @override
  Future<void> action(String op, List<String> ids) async {
    await _channel.invokeMethod<void>('action', {
      'op': op,
      'ids': ids,
    });
  }
}

class GapixImageProvider extends ImageProvider<GapixImageProvider> {
  const GapixImageProvider({
    required this.backend,
    required this.id,
    this.full = false,
    this.size = 400,
  });

  final GalleryBackend backend;
  final String id;
  final bool full;
  final int size;

  @override
  Future<GapixImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<GapixImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    GapixImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode),
      scale: 1.0,
      debugLabel: '${key.full ? "file" : "thumb"}:${key.id}@${key.size}',
    );
  }

  Future<ui.Codec> _loadAsync(
    GapixImageProvider key,
    ImageDecoderCallback decode,
  ) async {
    final Uint8List bytes = key.full
        ? await key.backend.file(key.id, maxSide: key.size)
        : await key.backend.thumb(key.id, side: key.size);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GapixImageProvider &&
        other.id == id &&
        other.full == full &&
        other.size == size &&
        identical(other.backend, backend);
  }

  @override
  int get hashCode => Object.hash(id, full, size, identityHashCode(backend));
}
