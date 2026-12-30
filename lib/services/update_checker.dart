import 'dart:convert';
import 'dart:io';

import '../constants/app_release.dart';
import '../state/app_settings.dart';

class UpdateInfo {
  const UpdateInfo({
    required this.tag,
    required this.version,
    required this.url,
    this.notes = '',
  });

  final String tag;
  final String version;
  final String url;
  final String notes;
}

/// Parses a semantic version like "v3.4.0" or "3.4.1-beta" into [major, minor, patch].
List<int> _parseSemver(String raw) {
  final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '').split('-').first;
  final parts = cleaned.split('.');
  return List<int>.generate(
    3,
    (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
  );
}

bool isNewerVersion(String current, String latest) {
  final c = _parseSemver(current);
  final l = _parseSemver(latest);
  for (var i = 0; i < 3; i++) {
    if (l[i] > c[i]) return true;
    if (l[i] < c[i]) return false;
  }
  return false;
}

class UpdateChecker {
  const UpdateChecker._();

  static const Duration _interval = Duration(hours: 24);

  /// Checks GitHub Releases using a tiny conditional GET (ETag + 24h throttle).
  /// Never blocks app usage when offline: automatic checks return null silently.
  static Future<UpdateInfo?> check({
    required AppSettings settings,
    bool force = false,
  }) async {
    if (!force) {
      if (!settings.autoCheckUpdate) return null;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (settings.lastUpdateCheckMs > 0 &&
          now - settings.lastUpdateCheckMs < _interval.inMilliseconds) {
        return null;
      }
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client
          .getUrl(Uri.parse(kLatestReleaseApi))
          .timeout(const Duration(seconds: 5));
      request.headers.set(HttpHeaders.userAgentHeader, 'Gapix/$kAppVersion');
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      if (!force && settings.updateEtag.isNotEmpty) {
        request.headers.set(HttpHeaders.ifNoneMatchHeader, settings.updateEtag);
      }

      final response = await request.close().timeout(const Duration(seconds: 5));
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      if (response.statusCode == HttpStatus.notModified) {
        settings.setUpdateCheckMeta(checkedAtMs: nowMs, etag: settings.updateEtag);
        return null;
      }

      if (response.statusCode != HttpStatus.ok) {
        if (force) {
          throw StateError('Gagal memeriksa pembaruan (HTTP ${response.statusCode}).');
        }
        return null;
      }

      final body = await response.transform(utf8.decoder).join();
      final etag = response.headers.value(HttpHeaders.etagHeader) ?? '';
      settings.setUpdateCheckMeta(checkedAtMs: nowMs, etag: etag);

      final data = jsonDecode(body) as Map<String, dynamic>;
      final tag = (data['tag_name'] as String?) ?? '';
      final rawUrl = (data['html_url'] as String?) ?? '';
      final parsed = Uri.tryParse(rawUrl);
      final safeUrl = (parsed != null &&
              parsed.scheme == 'https' &&
              parsed.host.toLowerCase() == 'github.com' &&
              parsed.path.toLowerCase().startsWith('/rozannouval/galeri-pixel/'))
          ? rawUrl
          : '$kRepoUrl/releases';
      final notes = (data['body'] as String?) ?? '';
      if (tag.isEmpty) return null;

      if (!isNewerVersion(kAppVersion, tag)) return null;
      if (!force && tag == settings.dismissedUpdateTag) return null;

      return UpdateInfo(
        tag: tag,
        version: tag.replaceFirst(RegExp(r'^[vV]'), ''),
        url: safeUrl,
        notes: notes,
      );
    } on Object {
      if (force) rethrow;
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
