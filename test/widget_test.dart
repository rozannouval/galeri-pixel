import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gapix/widgets/collage_screen.dart';
import 'package:gapix/widgets/editor_text_layer.dart';
import 'package:gapix/widgets/video_editor_screen.dart';
import 'package:gapix/constants/app_release.dart';
import 'package:gapix/main.dart';
import 'package:gapix/models/media_item.dart';
import 'package:gapix/services/gallery_channel.dart';
import 'package:gapix/services/update_checker.dart';
import 'package:gapix/state/app_settings.dart';
import 'package:gapix/utils/color_matrix.dart';
import 'package:gapix/widgets/cookie_petal_tile.dart';
import 'package:gapix/widgets/gapix_logo.dart';
import 'package:gapix/widgets/github_star_banner.dart';
import 'package:gapix/widgets/video_page.dart';
import 'package:gapix/widgets/floating_nav_bar.dart';
import 'package:gapix/widgets/media_viewer_screen.dart';
import 'package:gapix/widgets/photo_editor_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Minimal valid 1x1 PNG so images decode instantly in widget tests.
final Uint8List _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class FakeGalleryBackend implements GalleryBackend {
  FakeGalleryBackend(this.items);

  final List<MediaItem> items;
  final List<MediaItem> trashedItems = [];
  ShareSession currentSession = const ShareSession();
  final List<String> actions = [];
  final List<String> openedUrls = [];
  (List<String>, String)? lastMove;
  bool? lastStart;
  bool? lastEdit;
  String? lastHost;
  int? lastPort;
  int? lastMinutes;
  String? lastNetworkMode;
  Map<String, dynamic>? lastSavedPayload;

  bool allowCopyImage = true;
  bool allowAuth = true;
  bool authResult = true;
  bool permAllowed = true;
  bool permFull = true;
  bool permNotif = false;
  String? sharedAppText;
  List<String>? lastLockedIds;
  List<String>? lastFavoriteIds;
  final List<bool> secureScreenEvents = [];

  @override
  Future<GallerySnapshot> read() async => GallerySnapshot(
    items: List.of(items),
    allowed: permAllowed,
    full: permFull,
    sdkInt: 35,
  );

  @override
  Future<Uint8List> thumb(String id, {int side = 400}) async => _tinyPng;

  @override
  Future<Uint8List> file(
    String id, {
    int maxSide = 2048,
    bool raw = false,
  }) async => _tinyPng;

  @override
  Future<MediaDetails> details(String id) async => const MediaDetails(
    sections: [
      DetailSection(
        title: 'Berkas',
        rows: [('Nama berkas', 'pantai_bali.jpg')],
      ),
      DetailSection(
        title: 'Gambar',
        rows: [('Resolusi', '4000 × 3000 piksel')],
      ),
      DetailSection(title: 'Eksposur', rows: [('ISO', '100')]),
    ],
    lat: -8.65,
    lon: 115.21,
  );

  @override
  Future<void> requestPermission({String kind = 'media'}) async {
    actions.add('perm:$kind');
    if (kind == 'notifications') {
      permNotif = true;
    } else {
      permAllowed = true;
      permFull = true;
    }
  }

  @override
  Future<AppPermissions> permissionStatus() async => AppPermissions(
    allowed: permAllowed,
    full: permFull,
    notifications: permNotif,
  );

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
    lastStart = start;
    lastEdit = edit;
    lastHost = host;
    lastPort = port;
    lastMinutes = minutes;
    lastNetworkMode = networkMode;
    lastLockedIds = List.of(lockedIds);
    lastFavoriteIds = List.of(favoriteIds);
    currentSession = start
        ? ShareSession(
            url: networkMode == 'hotspot'
                ? 'http://192.168.43.1:2026'
                : 'http://$host.local:2026',
            pin: '0429',
            direct: 'http://192.168.43.1:2026',
            qrBytes: _tinyPng,
            write: edit,
            mode: networkMode == 'hotspot' ? 'hotspot' : 'wifi',
            startedAtMs: DateTime.now().millisecondsSinceEpoch - 5000,
            durationMs: minutes * 60000,
          )
        : const ShareSession();
  }

  @override
  Future<void> syncSessionMeta({
    required List<String> lockedIds,
    required List<String> favoriteIds,
  }) async {
    lastLockedIds = List.of(lockedIds);
    lastFavoriteIds = List.of(favoriteIds);
  }

  @override
  Future<void> setSecureScreen(bool enabled) async {
    secureScreenEvents.add(enabled);
  }

  @override
  Future<void> purgeMotionCache(List<String> ids) async {
    actions.add('purge:${ids.join(",")}');
  }

  @override
  Future<List<MediaItem>> readTrash() async => List.of(trashedItems);

  @override
  Future<bool> restoreTrash(List<String> ids) async {
    actions.add('restore:${ids.join(",")}');
    trashedItems.removeWhere((m) => ids.contains(m.id));
    return true;
  }

  @override
  Future<bool> deleteForever(List<String> ids) async {
    actions.add('delete_forever:${ids.join(",")}');
    trashedItems.removeWhere((m) => ids.contains(m.id));
    return true;
  }

  @override
  Future<ShareSession> session() async => currentSession;

  @override
  Future<bool> action(String op, List<String> ids) async {
    actions.add('$op:${ids.join(",")}');
    if (op == 'trash' || op == 'delete') {
      items.removeWhere((m) => ids.contains(m.id));
    }
    return true;
  }

  @override
  Future<SavedMediaResult> saveEdited(Map<String, dynamic> payload) async {
    lastSavedPayload = Map<String, dynamic>.from(payload);
    return const SavedMediaResult(
      uri: 'content://media/999',
      name: 'pantai_bali_edit_20261229_180000.jpg',
      album: 'DCIM/Camera/',
    );
  }

  @override
  Future<bool> moveItems(List<String> ids, String dest) async {
    lastMove = (List.of(ids), dest);
    return true;
  }

  @override
  Future<void> openUrl(String url) async => openedUrls.add(url);

  @override
  Future<void> openGeo(double lat, double lon) async => actions.add('geo');

  @override
  Future<int> clearCache() async => 1048576;

  @override
  Future<AppInfo> appInfo() async => const AppInfo(
    version: '3.8.0',
    build: 11,
    package: 'id.localgallery.lan',
    sdk: 35,
    android: '15',
    device: 'Pixel Test',
  );

  @override
  Future<bool> canAuthenticate() async => allowAuth;

  @override
  Future<bool> authenticate({
    required String title,
    String subtitle = '',
  }) async {
    actions.add('auth:$title');
    return authResult;
  }

  @override
  Future<void> shareApp(String text) async {
    sharedAppText = text;
  }

  @override
  Future<bool> canCopyImage() async => allowCopyImage;

  @override
  Future<bool> copyImageToClipboard(String id) async {
    actions.add('copy_clip:$id');
    return true;
  }

  @override
  Future<SavedMediaResult> captureVideoFrame(String id, int positionMs) async {
    actions.add('capture:$id@$positionMs');
    return const SavedMediaResult(
      uri: 'content://media/1000',
      name: 'Gapix_Frame_123.jpg',
      album: 'Pictures/Gapix/',
    );
  }

  @override
  Future<String?> extractMotionVideo(String id) async => null;
}

List<MediaItem> _sampleItems() {
  final day1 = DateTime(2026, 7, 20, 10, 0).millisecondsSinceEpoch;
  final day2 = DateTime(2026, 7, 19, 15, 30).millisecondsSinceEpoch;
  return [
    MediaItem(
      id: 'i1',
      name: 'pantai_bali.jpg',
      mimeType: 'image/jpeg',
      dateMs: day1,
      album: 'DCIM/Camera/',
      uri: 'content://media/1',
      durationSec: 0,
      sizeBytes: 2048000,
    ),
    MediaItem(
      id: 'i2',
      name: 'sunset_kuta.jpg',
      mimeType: 'image/jpeg',
      dateMs: day1 - 60000,
      album: 'DCIM/Camera/',
      uri: 'content://media/2',
      durationSec: 0,
      sizeBytes: 1536000,
    ),
    MediaItem(
      id: 'v3',
      name: 'ombak_video.mp4',
      mimeType: 'video/mp4',
      dateMs: day2,
      album: 'Pictures/Travel/',
      uri: 'content://media/3',
      durationSec: 75,
      sizeBytes: 12000000,
    ),
  ];
}

Future<(FakeGalleryBackend, AppSettings)> _boot(
  WidgetTester tester, {
  String lastSeenVersion = kAppVersion,
  bool onboardingDone = true,
}) async {
  SharedPreferences.setMockInitialValues({
    'lastSeenVersion': lastSeenVersion,
    'onboardingDone': onboardingDone,
  });
  final settings = await AppSettings.load();
  final backend = FakeGalleryBackend(_sampleItems());
  await tester.pumpWidget(
    GapixApp(backend: backend, settings: settings, checkUpdates: false),
  );
  await tester.pumpAndSettle();
  return (backend, settings);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('Pure logic', () {
    test('Collage cells cover the canvas without overlap', () {
      for (final layout in CollageLayout.values) {
        for (var n = 2; n <= 9; n++) {
          final cells = collageRects(n, layout);
          expect(cells, hasLength(n));
          expect(
            cells.fold<double>(0, (sum, r) => sum + r.width * r.height),
            closeTo(1, 1e-8),
          );
          for (var i = 0; i < n; i++) {
            for (final r in cells.skip(i + 1)) {
              final overlap = cells[i].intersect(r);
              expect(overlap.width < 1e-8 || overlap.height < 1e-8, isTrue);
            }
          }
        }
      }
    });
    test('Music trim respects the selected offset and output duration', () {
      expect(
        fitMusic(const RangeValues(4500, 25000), 6200),
        const RangeValues(4500, 10700),
      );
      expect(
        fitMusic(const RangeValues(250, 1000), 6200),
        const RangeValues(250, 1000),
      );
    });
    test('PhotoColorMatrix neutral and adjusted', () {
      expect(PhotoColorMatrix.compose(), equals(PhotoColorMatrix.identity()));
      final b = PhotoColorMatrix.compose(brightness: 0.4);
      expect(b[4], greaterThan(0));
      expect(
        PhotoColorMatrix.compose(preset: FilterPreset.bw),
        isNot(equals(PhotoColorMatrix.identity())),
      );
    });

    test('straightenScale math', () {
      expect(
        PhotoColorMatrix.straightenScale(1000, 800, 0),
        closeTo(1.0, 0.0001),
      );
      expect(PhotoColorMatrix.straightenScale(1000, 800, 15), greaterThan(1.1));
    });

    test('isNewerVersion semver comparison', () {
      expect(isNewerVersion('3.4.0', 'v3.5.0'), isTrue);
      expect(isNewerVersion('3.4.0', '3.4.1'), isTrue);
      expect(isNewerVersion('3.4.0', '4.0.0'), isTrue);
      expect(isNewerVersion('3.4.0', 'v3.4.0'), isFalse);
      expect(isNewerVersion('3.4.0', 'v3.3.9'), isFalse);
    });

    test('EditorCaption alignment cycling & social font presets', () {
      expect(
        kSocialFonts.map((f) => f.name),
        containsAll(['Klasik', 'Elegan', 'Kasual', 'Tebal', 'Vintage']),
      );
      expect(nextCaptionAlign(TextAlign.left), TextAlign.center);
      expect(nextCaptionAlign(TextAlign.center), TextAlign.right);
      expect(nextCaptionAlign(TextAlign.right), TextAlign.justify);
      expect(nextCaptionAlign(TextAlign.justify), TextAlign.left);
      expect(EditorCaption.maxScale, greaterThanOrEqualTo(0.45));
    });

    test('v4.1.0 sort, group, layout modes and English copyright', () {
      expect(
        SortMode.values.map((m) => m.label),
        containsAll(['Nama (A–Z)', 'Nama (Z–A)', 'Ukuran terbesar', 'Ukuran terkecil']),
      );
      expect(
        GroupMode.values.map((m) => m.label),
        containsAll(['Per hari', 'Per minggu', 'Per bulan', 'Per tahun']),
      );
      expect(GridLayout.mosaik.label, 'Sorotan');
      expect(FolderViewMode.daftar.label, 'Daftar');
      expect(kCopyrightLine, '© 2026 Rozan Nouval. All rights reserved.');
    });
  });

  testWidgets(
    'First-time 5-slide onboarding enforces media permission, asks notifications, no Lewati or Opsional',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'onboardingDone': false,
        'lastSeenVersion': '',
      });
      final settings = await AppSettings.load();
      final backend = FakeGalleryBackend(_sampleItems())
        ..permAllowed = false
        ..permFull = false
        ..permNotif = false;
      await tester.pumpWidget(
        GapixApp(backend: backend, settings: settings, checkUpdates: false),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Selamat Datang di Gapix'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      // Slide 1 -> Slide 2 triggers media permission automatically and requires grant.
      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Kelola Foto & Video dengan Mudah'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      expect(backend.actions, contains('perm:media'));
      // Let the async permissionStatus refresh settle and unlock "Lanjut".
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // Slide 3: Notification permission slide.
      expect(find.text('Tetap Terinformasi dengan Notifikasi'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      expect(backend.actions, contains('perm:notifications'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // Slide 4: Share Live.
      expect(find.text('Berbagi Cepat tanpa Kabel'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // Slide 5: Finish + GitHub Star (no "(Opsional)").
      expect(find.text('Selamat Menikmati Gapix!'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      expect(find.text('Suka dengan proyek ini?'), findsOneWidget);
      expect(find.textContaining('Opsional'), findsNothing);
      await tester.tap(find.text('Beri Star di GitHub'));
      await tester.pump();
      expect(backend.openedUrls, contains(kRepoUrl));
      await tester.tap(find.text('Mulai Jelajahi'));
      await tester.pumpAndSettle();
      expect(settings.onboardingDone, isTrue);
      expect(find.byType(FloatingNavBar), findsOneWidget);
    },
  );

  testWidgets('App lock gate protects gallery until biometric unlock', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'onboardingDone': true,
      'lastSeenVersion': kAppVersion,
      'appLockEnabled': true,
    });
    final settings = await AppSettings.load();
    final backend = FakeGalleryBackend(_sampleItems())..authResult = false;
    await tester.pumpWidget(
      GapixApp(backend: backend, settings: settings, checkUpdates: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gapix Terkunci'), findsOneWidget);
    expect(find.text('Buka Kunci'), findsOneWidget);
    expect(backend.actions, contains('auth:Buka Gapix'));
    expect(backend.secureScreenEvents, contains(true));

    // Now allow biometric unlock and tap "Buka Kunci".
    backend.authResult = true;
    await tester.tap(find.text('Buka Kunci'));
    await tester.pumpAndSettle();
    expect(find.text('Gapix Terkunci'), findsNothing);
    expect(backend.secureScreenEvents.last, isFalse);
    expect(find.byType(FloatingNavBar), findsOneWidget);
  });

  testWidgets('What\'s New sheet shows once after update and not on relaunch', (
    tester,
  ) async {
    await _boot(tester, lastSeenVersion: '3.3.0');
    expect(find.text('Yang Baru di Gapix $kAppVersion'), findsOneWidget);
    await tester.ensureVisible(find.text('Mulai jelajahi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai jelajahi'));
    await tester.pumpAndSettle();
    expect(find.text('Yang Baru di Gapix $kAppVersion'), findsNothing);

    // Relaunch with same version should NOT trigger sheet again.
    await _boot(tester, lastSeenVersion: kAppVersion);
    expect(find.text('Yang Baru di Gapix $kAppVersion'), findsNothing);
  });

  testWidgets(
    'Floating nav, 4 tabs, swipe, move folder, search, viewer & Share Live',
    (tester) async {
      // Use compact phone width so FloatingNavBar is rendered.
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final (backend, settings) = await _boot(tester);

      expect(find.byType(FloatingNavBar), findsOneWidget);
      expect(find.byType(CookiePetalTile), findsNWidgets(3));
      expect(find.text('Share Live'), findsOneWidget);
      // Welcome GitHub banner has GapixLogo, single GitHubMark, no close button, and doesn't shift grid.
      expect(find.byTooltip('Tutup ajakan'), findsNothing);
      expect(find.byType(GitHubMark), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GitHubStarBanner),
          matching: find.byType(GapixLogo),
        ),
        findsOneWidget,
      );
      final tileYBefore = tester
          .getTopLeft(find.byType(CookiePetalTile).first)
          .dy;
      await tester.longPress(find.byType(CookiePetalTile).first);
      await tester.pumpAndSettle();
      final tileYDuring = tester
          .getTopLeft(find.byType(CookiePetalTile).first)
          .dy;
      expect(tileYDuring, closeTo(tileYBefore, 0.5));
      // Selection bar uses Liquid Glass BackdropFilter in both dark and light mode.
      settings.setStyle(VisualStyle.glass);
      settings.setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsWidgets);
      settings.setThemeMode(ThemeMode.dark);
      settings.setStyle(VisualStyle.expressive);
      await tester.tap(find.byTooltip('Tutup pilihan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Beri Star di GitHub'));
      await tester.pumpAndSettle();
      expect(backend.openedUrls, contains(kRepoUrl));
      expect((await AppSettings.load()).starSeen, isTrue);
      expect(find.text('Beri Star di GitHub'), findsNothing);
      expect(find.text('Foto'), findsNothing);
      settings.setNavLabels(true);
      settings.setStyle(VisualStyle.glass);
      await tester.pumpAndSettle();
      expect(find.text('Foto'), findsOneWidget);
      final restored = await AppSettings.load();
      expect(restored.navLabels, isTrue);
      expect(restored.style, VisualStyle.glass);
      settings.setNavLabels(false);
      await tester.pumpAndSettle();

      // Select & Move folder (global "Pilih semua" removed, Sampah/Hapus highlighted).
      final firstTile = find.byType(CookiePetalTile).first;
      await tester.longPress(firstTile);
      await tester.pumpAndSettle();
      expect(find.text('1 dipilih'), findsOneWidget);
      expect(find.text('Pilih semua'), findsNothing);
      expect(find.text('Sampah'), findsOneWidget);
      expect(tester.widget<CookiePetalTile>(firstTile).marked, isTrue);

      await tester.tap(find.byTooltip('Pindahkan ke folder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Travel'));
      await tester.pumpAndSettle();
      expect(backend.lastMove?.$1, equals(['i1']));
      expect(backend.lastMove?.$2, 'Pictures/Travel/');

      // Per-date header selection still works to select items in a date section.
      await tester.tap(find.byIcon(Icons.check_circle_outline_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('2 dipilih'), findsOneWidget);
      await tester.tap(find.byTooltip('Tutup pilihan'));
      await tester.pumpAndSettle();

      // Foto tab filters images only (2 items).
      await tester.tap(find.bySemanticsLabel('Foto'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      final clip = find
          .descendant(
            of: find.byType(FloatingNavBar),
            matching: find.byType(ClipRRect),
          )
          .first;
      expect(
        tester.widget<ClipRRect>(clip).borderRadius,
        BorderRadius.circular(50),
      );
      expect(tester.getSize(clip).width, lessThan(300));
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsNWidgets(2));

      expect(find.text('Foto'), findsOneWidget);
      expect(find.text('Gapix'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.check_circle_outline_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('Kolase'), findsOneWidget);
      await tester.tap(find.byTooltip('Tutup pilihan'));
      await tester.pumpAndSettle();
      // Swipe left to Video tab (1 item).
      await tester.fling(find.byType(PageView), const Offset(-350, 0), 1200);
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsOneWidget);

      expect(find.text('Video'), findsOneWidget);
      expect(find.text('Gapix'), findsOneWidget);
      // Album/Folder tab keeps "Gapix" in navbar and shows permanent Favorit folder + create + list toggle.
      await tester.tap(find.bySemanticsLabel('Album'));
      await tester.pumpAndSettle();
      expect(find.text('Gapix'), findsOneWidget);
      expect(find.text('Folder'), findsOneWidget);
      expect(find.text('Favorit · 0'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(find.text('Camera · 2'), findsOneWidget);
      // Create custom folder directly from Folder tab -> appears at top right after Favorit.
      await tester.tap(find.text('Baru'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Liburan');
      await tester.tap(find.text('Buat folder'));
      await tester.pumpAndSettle();
      expect(find.text('Liburan · 0'), findsOneWidget);
      final liburanX = tester.getTopLeft(find.text('Liburan · 0')).dx;
      final cameraY = tester.getTopLeft(find.text('Camera · 2')).dy;
      final liburanY = tester.getTopLeft(find.text('Liburan · 0')).dy;
      expect(liburanY, lessThanOrEqualTo(cameraY));
      expect(liburanX, greaterThan(0));
      // Toggle to list view and back to grid view.
      await tester.tap(find.byTooltip('Tampilan daftar'));
      await tester.pumpAndSettle();
      expect(settings.folderView, FolderViewMode.daftar);
      expect(find.text('Liburan'), findsOneWidget);
      // Long-pressing folder in overview does NOT trigger delete dialog.
      await tester.longPress(find.text('Liburan'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus folder "Liburan"?'), findsNothing);
      // Open folder -> Pengaturan & Share Live are hidden; use 3-dot menu for Detail & Delete.
      await tester.tap(find.text('Liburan'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Pengaturan'), findsNothing);
      expect(find.text('Share Live'), findsNothing);
      await tester.tap(find.byTooltip('Opsi folder'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah item'), findsOneWidget);
      expect(find.text('Detail folder'), findsOneWidget);
      expect(find.text('Hapus folder'), findsOneWidget);
      await tester.tap(find.text('Detail folder'));
      await tester.pumpAndSettle();
      expect(find.text('Lokasi'), findsOneWidget);
      Navigator.pop(tester.element(find.text('Lokasi')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Opsi folder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus folder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Liburan'), findsNothing);
      await tester.tap(find.byTooltip('Tampilan grid'));
      await tester.pumpAndSettle();
      expect(settings.folderView, FolderViewMode.grid);
      // Back to Galeri.
      await tester.tap(find.bySemanticsLabel('Galeri'));
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsNWidgets(3));

      // Search filters and clears.
      await tester.tap(find.byTooltip('Cari'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'sunset');
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      // Share Live sheet uses custom settings & hotspot mode.
      settings.setHostName('rumah');
      settings.setPort(8080);
      settings.setSessionMinutes(60);
      settings.setNetworkMode(ShareNetworkMode.hotspot);
      await tester.tap(find.text('Share Live'));
      await tester.pumpAndSettle();
      expect(find.text('Mulai Share Live'), findsOneWidget);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai Share Live'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(backend.lastStart, isTrue);
      expect(backend.lastNetworkMode, 'hotspot');
      expect(find.text('Hotspot HP'), findsOneWidget);
      expect(find.text('Share Live aktif'), findsOneWidget);
      expect(find.text('PIN 0429'), findsOneWidget);
      expect(find.textContaining('Aktif '), findsOneWidget);

      await tester.ensureVisible(find.text('Hentikan Share Live'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hentikan Share Live'));
      await tester.pumpAndSettle();
      expect(backend.lastStart, isFalse);
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Viewer actions + Photo Editor markup drawing saves non-empty strokes',
    (tester) async {
      final (backend, settings) = await _boot(tester);

      await tester.tap(find.byType(CookiePetalTile).first);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewerScreen), findsOneWidget);

      await tester.drag(find.byType(InteractiveViewer), const Offset(0, -140));
      await tester.pumpAndSettle();
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('Buka lokasi di peta'), findsOneWidget);
      Navigator.pop(tester.element(find.byType(DraggableScrollableSheet)));
      await tester.pumpAndSettle();

      // Edit -> PhotoEditorScreen -> Rotate -> Markup draw -> Save copy.
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoEditorScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Putar 90°'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Buramkan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buramkan'));
      await tester.pumpAndSettle();
      // Quick-transform bar hides on non-crop tabs to give the canvas more space.
      expect(find.byTooltip('Putar 90°'), findsNothing);
      await tester.tap(find.text('Seluruh foto'));
      await tester.pumpAndSettle();
      // Selected tool tile uses tonal container fill with zero border.
      final activeContainers = tester.widgetList<AnimatedContainer>(
        find.descendant(
          of: find.byType(PhotoEditorScreen),
          matching: find.byType(AnimatedContainer),
        ),
      );
      for (final c in activeContainers) {
        final dec = c.decoration;
        if (dec is BoxDecoration) {
          expect(dec.border, isNull);
        }
      }
      await tester.ensureVisible(find.text('Mask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Markup'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Markup'));
      await tester.pumpAndSettle();

      // Draw a stroke across the center of the editor canvas.
      final center = tester.getCenter(find.byType(PhotoEditorScreen));
      final gesture = await tester.startGesture(
        center + const Offset(-40, -20),
      );
      await gesture.moveBy(const Offset(60, 40));
      await gesture.moveBy(const Offset(40, -10));
      await gesture.up();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Teks'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teks'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah teks'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Jakarta');
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Ubah teks'), findsOneWidget);
      expect(find.text('Elegan'), findsOneWidget);
      await tester.tap(find.text('Elegan'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Rata tengah'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Rata kanan'), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text('Simpan salinan'));
        for (var i = 0; i < 100 && backend.lastSavedPayload == null; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();

      expect(find.byType(PhotoEditorScreen), findsNothing);
      expect(backend.lastSavedPayload, isNotNull);
      expect(backend.lastSavedPayload!['lettering'], isA<Uint8List>());
      expect(backend.lastSavedPayload!['rotateTurns'], 1);
      expect(backend.lastSavedPayload!['blurMode'], 'full');
      expect(backend.lastSavedPayload!['blurStrength'], greaterThan(0));
      final masks = backend.lastSavedPayload!['masks'] as List;
      expect(masks.length, 2);
      expect(masks.first['matrix'], hasLength(20));
      final strokes = backend.lastSavedPayload!['strokes'] as List<dynamic>;
      expect(strokes.length, 1);
      expect((strokes.first as Map<String, dynamic>)['points'], isNotEmpty);

      // Favorite & Three-dot menu -> Detail.
      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();
      expect(settings.isFavorite('i1'), isTrue);

      await tester.tap(find.byTooltip('Opsi lainnya'));
      await tester.pumpAndSettle();
      expect(find.text('Pindahkan ke folder…'), findsOneWidget);
      expect(find.text('Salin ke clipboard'), findsOneWidget);
      expect(find.text('Kunci di Brankas'), findsOneWidget);
      await tester.tap(find.text('Detail').last);
      await tester.pumpAndSettle();
      expect(find.text('4000 × 3000 piksel'), findsOneWidget);
    },
  );

  testWidgets('Multi-select blur persists and can be reversed from viewer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final (_, settings) = await _boot(tester);
    final tiles = find.byType(CookiePetalTile);
    await tester.longPress(tiles.first);
    await tester.pumpAndSettle();
    await tester.tap(tiles.at(1));
    await tester.pumpAndSettle();
    final blur = find.byTooltip('Buramkan gambar');
    expect(
      tester.getCenter(find.text('Sampah')).dx,
      greaterThan(tester.getCenter(blur).dx),
    );
    await tester.tap(blur);
    await tester.pumpAndSettle();
    final saved = await AppSettings.load();
    expect(saved.isBlurred('i1'), isTrue);
    expect(saved.isBlurred('i2'), isTrue);
    expect(saved.isBlurred('v3'), isFalse);
    expect(tester.widget<CookiePetalTile>(tiles.first).blurred, isTrue);
    await tester.tap(tiles.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bagikan'));
    await tester.pumpAndSettle();
    expect(find.text('Tampilkan foto asli?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    // Buramkan / Perjelas is now inside the 3-dot menu (⋮) in the photo viewer.
    await tester.tap(find.byTooltip('Opsi lainnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perjelas foto'));
    await tester.pumpAndSettle();
    expect(settings.isBlurred('i1'), isFalse);
    expect(settings.isBlurred('i2'), isTrue);
    await tester.tap(find.byTooltip('Opsi lainnya'));
    await tester.pumpAndSettle();
    expect(find.text('Buramkan foto'), findsOneWidget);
    Navigator.pop(tester.element(find.text('Buramkan foto')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(tester.widget<CookiePetalTile>(tiles.first).blurred, isFalse);
    tester.view.physicalSize = const Size(320, 720);
    await tester.pumpAndSettle();
    await tester.longPress(tiles.at(1));
    await tester.pumpAndSettle();
    final unblur = find.byTooltip('Hilangkan buram');
    expect(
      tester.getCenter(find.byTooltip('Sampah')).dx,
      greaterThan(tester.getCenter(unblur).dx),
    );
    await tester.tap(unblur);
    await tester.pumpAndSettle();
    expect((await AppSettings.load()).isBlurred('i2'), isFalse);
  });

  testWidgets('Playback slider keeps the full row on small phones', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlaybackTimeline(
            position: const Duration(hours: 1),
            duration: const Duration(hours: 2),
            slider: Slider(value: .5, onChanged: (_) {}),
            actions: List.generate(
              5,
              (_) => IconButton(
                onPressed: () {},
                icon: const Icon(Icons.volume_up),
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(Slider)).width,
      greaterThanOrEqualTo(300),
    );
    expect(
      tester.getBottomLeft(find.byType(Slider)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(IconButton).first).dy),
    );
  });

  testWidgets('Trash screen lists trashed media, restores and deletes forever', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final (backend, _) = await _boot(tester);
    backend.trashedItems.addAll([
      MediaItem(
        id: 't1',
        name: 'hapus_1.jpg',
        mimeType: 'image/jpeg',
        dateMs: DateTime(2026, 7, 18).millisecondsSinceEpoch,
        album: 'DCIM/Camera/',
        uri: 'content://media/t1',
        durationSec: 0,
        sizeBytes: 512000,
      ),
      MediaItem(
        id: 't2',
        name: 'hapus_2.jpg',
        mimeType: 'image/jpeg',
        dateMs: DateTime(2026, 7, 17).millisecondsSinceEpoch,
        album: 'DCIM/Camera/',
        uri: 'content://media/t2',
        durationSec: 0,
        sizeBytes: 256000,
      ),
    ]);

    await tester.tap(find.bySemanticsLabel('Album'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sampah'));
    await tester.pumpAndSettle();
    expect(find.text('Sampah'), findsOneWidget);
    expect(find.byType(CookiePetalTile), findsNWidgets(2));

    // Restore first item.
    await tester.tap(find.byType(CookiePetalTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pulihkan'));
    await tester.pumpAndSettle();
    expect(backend.actions, contains('restore:t1'));
    expect(find.byType(CookiePetalTile), findsOneWidget);

    // Permanently delete remaining item.
    await tester.tap(find.byType(CookiePetalTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus permanen'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Hapus permanen'),
      ),
    );
    await tester.pumpAndSettle();
    expect(backend.actions, contains('delete_forever:t2'));
    expect(find.text('Sampah kosong'), findsOneWidget);
  });

  testWidgets(
    'Settings hub: Share Live, Keamanan, Legal, Bagikan Aplikasi & GitHub Star',
    (tester) async {
      final (backend, settings) = await _boot(tester);
      expect(settings.sessionMinutes, 30);

      await tester.tap(find.byTooltip('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Keamanan'), findsOneWidget);

      // Navigate into Share Live sub-page.
      await tester.tap(find.text('Share Live'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mode jaringan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hotspot HP saja'));
      await tester.pumpAndSettle();
      expect(settings.networkMode, ShareNetworkMode.hotspot);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Tentang & Bantuan'), findsNothing);
      await tester.ensureVisible(find.text('Bagikan aplikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bagikan aplikasi'));
      await tester.pump();
      expect(backend.sharedAppText, contains(kRepoUrl));

      await tester.ensureVisible(find.text('Suka menggunakan Gapix?'));
      await tester.pumpAndSettle();
      expect(find.byType(GitHubMark), findsWidgets);
      expect(find.byIcon(Icons.star_rounded), findsWidgets);
      await tester.tap(find.text('Suka menggunakan Gapix?'));
      await tester.pump();
      expect(backend.openedUrls, contains(kRepoUrl));

      // Toggle App Lock inside Keamanan sub-page.
      await tester.scrollUntilVisible(find.text('Keamanan'), -200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keamanan'));
      await tester.pumpAndSettle();
      expect(find.text('Kunci galeri saat dibuka'), findsOneWidget);
      await tester.tap(find.text('Kunci galeri saat dibuka'));
      await tester.pumpAndSettle();
      expect(settings.appLockEnabled, isTrue);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Kebijakan Privasi'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kebijakan Privasi'));
      await tester.pumpAndSettle();
      expect(find.text('1. Prinsip Lokal & Tanpa Cloud'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text(kCopyrightLine), 200);
      expect(find.text(kCopyrightLine), findsOneWidget);
    },
  );
}
