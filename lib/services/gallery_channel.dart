import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';

GallerySnapshot _parseSnapshot(String raw) =>
    GallerySnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);

abstract class GalleryBackend {
  Future<GallerySnapshot> read();
  Future<Uint8List> thumb(String id, {int side = 400});
  Future<Uint8List> file(String id, {int maxSide = 2048, bool raw = false});
  Future<MediaDetails> details(String id);
  Future<void> requestPermission({String kind = 'media'});
  Future<AppPermissions> permissionStatus();
  Future<void> setServer({
    required bool start,
    required bool edit,
    String host = 'gapix',
    int port = 0,
    int minutes = 120,
    bool mdns = true,
    String networkMode = 'otomatis',
    List<String> lockedIds = const [],
    List<String> favoriteIds = const [],
  });
  Future<void> syncSessionMeta({
    required List<String> lockedIds,
    required List<String> favoriteIds,
  });
  Future<void> setSecureScreen(bool enabled);
  Future<void> purgeMotionCache(List<String> ids);
  Future<List<MediaItem>> readTrash();
  Future<bool> restoreTrash(List<String> ids);
  Future<bool> deleteForever(List<String> ids);
  Future<ShareSession> session();

  /// Returns true when the action completed (or was approved by the user).
  Future<bool> action(String op, List<String> ids);
  Future<SavedMediaResult> saveEdited(Map<String, dynamic> payload);
  Future<bool> moveItems(List<String> ids, String dest);
  Future<void> openUrl(String url);
  Future<void> openGeo(double lat, double lon);
  Future<int> clearCache();
  Future<AppInfo> appInfo();
  Future<bool> canAuthenticate();
  Future<bool> authenticate({required String title, String subtitle = ''});
  Future<void> shareApp(String text);
  Future<bool> canCopyImage();
  Future<bool> copyImageToClipboard(String id);
  Future<SavedMediaResult> captureVideoFrame(String id, int positionMs);
  Future<String?> extractMotionVideo(String id);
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
    // Parsing thousands of rows must not block the UI thread while scrolling.
    return compute(_parseSnapshot, raw);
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
  Future<Uint8List> file(
    String id, {
    int maxSide = 2048,
    bool raw = false,
  }) async {
    final bytes = await _channel.invokeMethod<Uint8List>('file', {
      'id': id,
      'maxSide': maxSide,
      'raw': raw,
    });
    if (bytes == null || bytes.isEmpty) {
      throw StateError('Berkas kosong untuk $id');
    }
    return bytes;
  }

  @override
  Future<MediaDetails> details(String id) async {
    final raw = await _channel.invokeMethod<String>('details', {'id': id});
    return MediaDetails.fromJson(jsonDecode(raw ?? '{}') as Map<String, dynamic>);
  }

  @override
  Future<void> requestPermission({String kind = 'media'}) async {
    await _channel.invokeMethod<void>('permission', {'kind': kind});
  }

  @override
  Future<AppPermissions> permissionStatus() async {
    final raw = await _channel.invokeMethod<String>('permissionStatus');
    return AppPermissions.fromJson(jsonDecode(raw ?? '{}') as Map<String, dynamic>);
  }

  @override
  Future<void> setServer({
    required bool start,
    required bool edit,
    String host = 'gapix',
    int port = 0,
    int minutes = 120,
    bool mdns = true,
    String networkMode = 'otomatis',
    List<String> lockedIds = const [],
    List<String> favoriteIds = const [],
  }) async {
    await _channel.invokeMethod<void>('server', {
      'start': start,
      'edit': edit,
      'host': host,
      'port': port,
      'minutes': minutes,
      'mdns': mdns,
      'networkMode': networkMode,
      'locked': lockedIds,
      'favorites': favoriteIds,
    });
  }

  @override
  Future<void> syncSessionMeta({
    required List<String> lockedIds,
    required List<String> favoriteIds,
  }) async {
    await _channel.invokeMethod<void>('syncSessionMeta', {
      'locked': lockedIds,
      'favorites': favoriteIds,
    });
  }

  @override
  Future<void> setSecureScreen(bool enabled) async {
    await _channel.invokeMethod<void>('setSecureScreen', {'enabled': enabled});
  }

  @override
  Future<void> purgeMotionCache(List<String> ids) async {
    if (ids.isEmpty) return;
    await _channel.invokeMethod<void>('purgeMotionCache', {'ids': ids});
  }

  @override
  Future<List<MediaItem>> readTrash() async {
    final raw = await _channel.invokeMethod<String>('readTrash');
    if (raw == null || raw.isEmpty) return const [];
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final rows = (data['rows'] as List<dynamic>?) ?? const [];
    return rows
        .whereType<List<dynamic>>()
        .map(MediaItem.fromRow)
        .toList(growable: false);
  }

  @override
  Future<bool> restoreTrash(List<String> ids) async {
    final ok = await _channel.invokeMethod<bool>('restoreTrash', {'ids': ids});
    return ok ?? false;
  }

  @override
  Future<bool> deleteForever(List<String> ids) async {
    final ok = await _channel.invokeMethod<bool>('deleteForever', {'ids': ids});
    return ok ?? false;
  }

  @override
  Future<ShareSession> session() async {
    final raw = await _channel.invokeMethod<String>('session');
    if (raw == null || raw.isEmpty) return const ShareSession();
    return ShareSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<bool> action(String op, List<String> ids) async {
    final ok = await _channel.invokeMethod<bool>('action', {
      'op': op,
      'ids': ids,
    });
    return ok ?? false;
  }

  @override
  Future<SavedMediaResult> saveEdited(Map<String, dynamic> payload) async {
    final raw = await _channel.invokeMethod<String>('saveEdited', payload);
    if (raw == null || raw.isEmpty) {
      throw StateError('Gagal menyimpan hasil edit.');
    }
    return SavedMediaResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<bool> moveItems(List<String> ids, String dest) async {
    final ok = await _channel.invokeMethod<bool>('move', {
      'ids': ids,
      'dest': dest,
    });
    return ok ?? false;
  }

  @override
  Future<void> openUrl(String url) async {
    await _channel.invokeMethod<void>('openUrl', {'url': url});
  }

  @override
  Future<void> openGeo(double lat, double lon) async {
    await _channel.invokeMethod<void>('geo', {'lat': lat, 'lon': lon});
  }

  @override
  Future<int> clearCache() async =>
      (await _channel.invokeMethod<int>('clearCache')) ?? 0;

  @override
  Future<AppInfo> appInfo() async {
    final raw = await _channel.invokeMethod<String>('appInfo');
    return AppInfo.fromJson(jsonDecode(raw ?? '{}') as Map<String, dynamic>);
  }

  @override
  Future<bool> canAuthenticate() async =>
      (await _channel.invokeMethod<bool>('canAuthenticate')) ?? false;

  @override
  Future<bool> authenticate({
    required String title,
    String subtitle = '',
  }) async {
    final ok = await _channel.invokeMethod<bool>('authenticate', {
      'title': title,
      'subtitle': subtitle,
    });
    return ok ?? false;
  }

  @override
  Future<void> shareApp(String text) async {
    await _channel.invokeMethod<void>('shareApp', {'text': text});
  }

  @override
  Future<bool> canCopyImage() async =>
      (await _channel.invokeMethod<bool>('canCopyImage')) ?? false;

  @override
  Future<bool> copyImageToClipboard(String id) async {
    final ok = await _channel.invokeMethod<bool>('copyImageToClipboard', {
      'id': id,
    });
    return ok ?? false;
  }

  @override
  Future<SavedMediaResult> captureVideoFrame(String id, int positionMs) async {
    final raw = await _channel.invokeMethod<String>('captureVideoFrame', {
      'id': id,
      'positionMs': positionMs,
    });
    if (raw == null || raw.isEmpty) {
      throw StateError('Gagal mengambil frame video.');
    }
    return SavedMediaResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<String?> extractMotionVideo(String id) async {
    return _channel.invokeMethod<String>('extractMotionVideo', {'id': id});
  }
}

class GapixImageProvider extends ImageProvider<GapixImageProvider> {
  const GapixImageProvider({
    required this.backend,
    required this.id,
    this.full = false,
    this.size = 400,
    this.raw = false,
  });

  final GalleryBackend backend;
  final String id;
  final bool full;
  final int size;
  final bool raw;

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
        ? await key.backend.file(key.id, maxSide: key.size, raw: key.raw)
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
        other.raw == raw &&
        identical(other.backend, backend);
  }

  @override
  int get hashCode =>
      Object.hash(id, full, size, raw, identityHashCode(backend));
}
