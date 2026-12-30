import 'dart:convert';
import 'dart:typed_data';

class MediaItem {
  const MediaItem({
    required this.id,
    required this.name,
    required this.mimeType,
    required this.dateMs,
    required this.album,
    required this.uri,
    required this.durationSec,
    this.sizeBytes = 0,
    this.isMotion = false,
  });

  final String id;
  final String name;
  final String mimeType;
  final int dateMs;
  final String album;
  final String uri;
  final int durationSec;
  final int sizeBytes;
  final bool isMotion;

  bool get isVideo => mimeType.startsWith('video/');
  bool get isGif =>
      mimeType == 'image/gif' || name.toLowerCase().endsWith('.gif');
  bool get isAnimatedWebp =>
      mimeType == 'image/webp' || name.toLowerCase().endsWith('.webp');
  bool get isRaw =>
      mimeType.contains('dng') ||
      mimeType.contains('raw') ||
      name.toLowerCase().endsWith('.dng');
  bool get isAnimatedFormat => isGif || isAnimatedWebp;

  String get albumName {
    final parts = album.split('/').where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? 'Lainnya' : parts.last;
  }

  String get formattedDuration {
    final minutes = durationSec ~/ 60;
    final seconds = (durationSec % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get formattedSize {
    if (sizeBytes >= 1073741824) {
      return '${(sizeBytes / 1073741824).toStringAsFixed(1)} GB';
    }
    if (sizeBytes >= 1048576) {
      return '${(sizeBytes / 1048576).toStringAsFixed(1)} MB';
    }
    if (sizeBytes > 0) {
      return '${(sizeBytes / 1024).ceil()} KB';
    }
    return '';
  }

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(dateMs);

  factory MediaItem.fromRow(List<dynamic> row) {
    return MediaItem(
      id: row[0] as String,
      name: row[1] as String,
      mimeType: row[2] as String,
      dateMs: (row[3] as num).toInt(),
      album: row[4] as String,
      uri: row[5] as String,
      durationSec: (row[6] as num).toInt(),
      sizeBytes: row.length > 7 ? (row[7] as num).toInt() : 0,
      isMotion: row.length > 8 && row[8] == true,
    );
  }
}

class GallerySnapshot {
  const GallerySnapshot({
    required this.items,
    required this.allowed,
    required this.full,
    this.sdkInt = 35,
  });

  final List<MediaItem> items;
  final bool allowed;
  final bool full;
  final int sdkInt;

  factory GallerySnapshot.fromJson(Map<String, dynamic> json) {
    final rawRows = (json['rows'] as List<dynamic>?) ?? const [];
    return GallerySnapshot(
      items: rawRows
          .whereType<List<dynamic>>()
          .map(MediaItem.fromRow)
          .toList(growable: false),
      allowed: json['allowed'] == true,
      full: json['full'] == true,
      sdkInt: (json['sdkInt'] as num?)?.toInt() ?? 35,
    );
  }
}

class ShareSession {
  const ShareSession({
    this.url = '',
    this.pin = '',
    this.direct = '',
    this.qrBytes,
    this.write = false,
    this.mode = '',
    this.startedAtMs = 0,
    this.durationMs = 0,
  });

  final String url;
  final String pin;
  final String direct;
  final Uint8List? qrBytes;
  final bool write;
  final String mode;
  final int startedAtMs;
  final int durationMs;

  bool get isOnline => url.startsWith('http');
  bool get hasError => url.isNotEmpty && !isOnline;

  factory ShareSession.fromJson(Map<String, dynamic> json) {
    final qrB64 = (json['qrBase64'] as String?) ?? '';
    Uint8List? qr;
    if (qrB64.isNotEmpty) {
      try {
        qr = base64Decode(qrB64);
      } catch (_) {
        qr = null;
      }
    }
    return ShareSession(
      url: (json['url'] as String?) ?? '',
      pin: (json['pin'] as String?) ?? '',
      direct: (json['direct'] as String?) ?? '',
      qrBytes: qr,
      write: json['write'] == true,
      mode: (json['mode'] as String?) ?? '',
      startedAtMs: (json['startedAtMs'] as num?)?.toInt() ?? 0,
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
    );
  }

  bool sameMeta(ShareSession other) =>
      url == other.url &&
      pin == other.pin &&
      direct == other.direct &&
      write == other.write &&
      mode == other.mode &&
      startedAtMs == other.startedAtMs &&
      durationMs == other.durationMs &&
      (qrBytes?.length ?? 0) == (other.qrBytes?.length ?? 0);
}

class SavedMediaResult {
  const SavedMediaResult({
    required this.uri,
    required this.name,
    required this.album,
  });

  final String uri;
  final String name;
  final String album;

  factory SavedMediaResult.fromJson(Map<String, dynamic> json) => SavedMediaResult(
        uri: (json['uri'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        album: (json['album'] as String?) ?? '',
      );
}

class AlbumGroup {
  const AlbumGroup({
    required this.path,
    required this.name,
    this.cover,
    required this.count,
    this.isFavorite = false,
    this.isCustom = false,
  });

  final String path;
  final String name;
  final MediaItem? cover;
  final int count;
  final bool isFavorite;
  final bool isCustom;
}

class DetailSection {
  const DetailSection({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;
}

class MediaDetails {
  const MediaDetails({required this.sections, this.lat, this.lon});

  final List<DetailSection> sections;
  final double? lat;
  final double? lon;

  bool get hasGeo => lat != null && lon != null;

  factory MediaDetails.fromJson(Map<String, dynamic> json) {
    final raw = (json['sections'] as List<dynamic>?) ?? const [];
    return MediaDetails(
      sections: raw.map((s) {
        final m = s as Map<String, dynamic>;
        final rows = (m['rows'] as List<dynamic>? ?? const []).map((r) {
          final pair = r as List<dynamic>;
          return (pair[0] as String, pair[1] as String);
        }).toList(growable: false);
        return DetailSection(title: m['title'] as String, rows: rows);
      }).toList(growable: false),
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
    );
  }
}

class AppInfo {
  const AppInfo({
    this.version = '',
    this.build = 0,
    this.package = '',
    this.sdk = 0,
    this.android = '',
    this.device = '',
  });

  final String version;
  final int build;
  final String package;
  final int sdk;
  final String android;
  final String device;

  factory AppInfo.fromJson(Map<String, dynamic> json) => AppInfo(
        version: (json['version'] as String?) ?? '',
        build: (json['build'] as num?)?.toInt() ?? 0,
        package: (json['package'] as String?) ?? '',
        sdk: (json['sdk'] as num?)?.toInt() ?? 0,
        android: (json['android'] as String?) ?? '',
        device: (json['device'] as String?) ?? '',
      );
}

class AppPermissions {
  const AppPermissions({
    this.allowed = false,
    this.full = false,
    this.location = false,
    this.notifications = false,
  });

  final bool allowed;
  final bool full;
  final bool location;
  final bool notifications;

  factory AppPermissions.fromJson(Map<String, dynamic> json) => AppPermissions(
        allowed: json['allowed'] == true,
        full: json['full'] == true,
        location: json['location'] == true,
        notifications: json['notifications'] == true,
      );
}
