import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gapix/main.dart';
import 'package:gapix/models/media_item.dart';
import 'package:gapix/services/gallery_channel.dart';
import 'package:gapix/state/app_settings.dart';
import 'package:gapix/utils/color_matrix.dart';
import 'package:gapix/widgets/cookie_petal_tile.dart';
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
  ShareSession currentSession = const ShareSession();
  final List<String> actions = [];
  bool? lastStart;
  bool? lastEdit;
  String? lastHost;
  int? lastPort;
  int? lastMinutes;
  String? lastNetworkMode;
  Map<String, dynamic>? lastSavedPayload;

  @override
  Future<GallerySnapshot> read() async => GallerySnapshot(
        items: List.of(items),
        allowed: true,
        full: true,
        sdkInt: 35,
      );

  @override
  Future<Uint8List> thumb(String id, {int side = 400}) async => _tinyPng;

  @override
  Future<Uint8List> file(String id, {int maxSide = 2048}) async => _tinyPng;

  @override
  Future<MediaDetails> details(String id) async => const MediaDetails(
        sections: [
          DetailSection(title: 'Berkas', rows: [('Nama berkas', 'pantai_bali.jpg')]),
          DetailSection(title: 'Gambar', rows: [('Resolusi', '4000 × 3000 piksel')]),
          DetailSection(title: 'Eksposur', rows: [('ISO', '100')]),
        ],
        lat: -8.65,
        lon: 115.21,
      );

  @override
  Future<void> requestPermission({String kind = 'media'}) async {}

  @override
  Future<AppPermissions> permissionStatus() async =>
      const AppPermissions(allowed: true, full: true);

  @override
  Future<void> setServer({
    required bool start,
    required bool edit,
    String host = 'gapix',
    int port = 0,
    int minutes = 120,
    bool mdns = true,
    String networkMode = 'otomatis',
  }) async {
    lastStart = start;
    lastEdit = edit;
    lastHost = host;
    lastPort = port;
    lastMinutes = minutes;
    lastNetworkMode = networkMode;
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
          )
        : const ShareSession();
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
  Future<void> openGeo(double lat, double lon) async => actions.add('geo');

  @override
  Future<int> clearCache() async => 1048576;

  @override
  Future<AppInfo> appInfo() async => const AppInfo(
        version: '3.3.0',
        build: 6,
        package: 'id.localgallery.lan',
        sdk: 35,
        android: '15',
        device: 'Pixel Test',
      );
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

Future<(FakeGalleryBackend, AppSettings)> _boot(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final settings = await AppSettings.load();
  final backend = FakeGalleryBackend(_sampleItems());
  await tester.pumpWidget(GapixApp(backend: backend, settings: settings));
  await tester.pumpAndSettle();
  return (backend, settings);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('PhotoColorMatrix & straightenScale', () {
    test('compose returns identity when all values are neutral', () {
      final m = PhotoColorMatrix.compose();
      expect(m, equals(PhotoColorMatrix.identity()));
    });

    test('compose modifies matrix when brightness or preset changes', () {
      final b = PhotoColorMatrix.compose(brightness: 0.4);
      expect(b[4], greaterThan(0));
      final bw = PhotoColorMatrix.compose(preset: FilterPreset.bw);
      expect(bw, isNot(equals(PhotoColorMatrix.identity())));
    });

    test('straightenScale is 1.0 at 0 deg and > 1.0 when rotated', () {
      expect(PhotoColorMatrix.straightenScale(1000, 800, 0), closeTo(1.0, 0.0001));
      expect(PhotoColorMatrix.straightenScale(1000, 800, 15), greaterThan(1.1));
    });
  });

  testWidgets('Selection, search, tabs, viewer paging, and sharing sheet', (tester) async {
    final (backend, settings) = await _boot(tester);

    expect(find.byType(CookiePetalTile), findsNWidgets(3));
    expect(find.text('Gapix'), findsOneWidget);

    final firstTile = find.byType(CookiePetalTile).first;
    await tester.longPress(firstTile);
    await tester.pumpAndSettle();
    expect(find.text('1 dipilih'), findsOneWidget);
    expect(tester.widget<CookiePetalTile>(firstTile).marked, isTrue);

    await tester.tap(find.text('Pilih semua'));
    await tester.pumpAndSettle();
    expect(find.text('3 dipilih'), findsOneWidget);

    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(find.text('Gapix'), findsOneWidget);

    final dateHeaders = find.byWidgetPredicate(
      (w) =>
          w is Semantics && (w.properties.label?.startsWith('Pilih tanggal ') ?? false),
    );
    await tester.tap(dateHeaders.first);
    await tester.pumpAndSettle();
    expect(find.text('2 dipilih'), findsOneWidget);
    await tester.tap(dateHeaders.first);
    await tester.pumpAndSettle();
    expect(find.text('Gapix'), findsOneWidget);

    await tester.tap(find.byTooltip('Cari'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sunset');
    await tester.pumpAndSettle();
    expect(find.byType(CookiePetalTile), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(CookiePetalTile), findsNWidgets(3));

    await tester.tap(find.text('Album'));
    await tester.pumpAndSettle();
    expect(find.byType(CookiePetalTile), findsNWidgets(2));
    expect(find.text('Camera · 2'), findsOneWidget);
    await tester.tap(find.byType(CookiePetalTile).first);
    await tester.pumpAndSettle();
    expect(find.text('Camera'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Video'));
    await tester.pumpAndSettle();
    expect(find.byType(CookiePetalTile), findsOneWidget);
    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();
    expect(find.byType(CookiePetalTile), findsNWidgets(3));

    // Viewer: open first photo and swipe to the next one.
    await tester.tap(find.byType(CookiePetalTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewerScreen), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewerScreen), findsNothing);

    // Sharing sheet uses custom domain/port/duration/mode from settings.
    settings.setHostName('rumah');
    settings.setPort(8080);
    settings.setSessionMinutes(60);
    settings.setNetworkMode(ShareNetworkMode.hotspot);
    await tester.tap(find.text('Bagikan'));
    await tester.pumpAndSettle();
    expect(find.text('Bagikan via Wi-Fi'), findsOneWidget);
    expect(find.text('Alamat: Alamat IP Hotspot'), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai berbagi'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(backend.lastStart, isTrue);
    expect(backend.lastEdit, isTrue);
    expect(backend.lastHost, 'rumah');
    expect(backend.lastPort, 8080);
    expect(backend.lastMinutes, 60);
    expect(backend.lastNetworkMode, 'hotspot');
    expect(find.text('Hotspot HP'), findsOneWidget);
    expect(find.text('http://192.168.43.1:2026'), findsOneWidget);
    expect(find.text('PIN 0429'), findsOneWidget);

    await tester.ensureVisible(find.text('Hentikan sesi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hentikan sesi'));
    await tester.pumpAndSettle();
    expect(backend.lastStart, isFalse);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
  });

  testWidgets('Viewer actions: favorite, details menu, share, in-app editor, delete',
      (tester) async {
    final (backend, settings) = await _boot(tester);

    await tester.tap(find.byType(CookiePetalTile).first);
    await tester.pumpAndSettle();

    for (final label in ['Bagikan', 'Edit', 'Favorit', 'Hapus']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Bagikan'));
    await tester.pump();
    expect(backend.actions, contains('send:i1'));

    // Edit opens the in-app PhotoEditorScreen.
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoEditorScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Putar 90°'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sesuaikan'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan salinan'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoEditorScreen), findsNothing);
    expect(backend.lastSavedPayload, isNotNull);
    expect(backend.lastSavedPayload!['rotateTurns'], 1);
    expect(
      backend.lastSavedPayload!['matrix'],
      isNot(equals(PhotoColorMatrix.identity())),
    );
    expect(backend.lastSavedPayload!['cropLeft'], 0.0);
    expect(backend.lastSavedPayload!['cropRight'], 1.0);
    expect(find.textContaining('Salinan tersimpan:'), findsOneWidget);

    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(settings.isFavorite('i1'), isTrue);

    // Three-dot menu -> Detail with complete info.
    await tester.tap(find.byTooltip('Opsi lainnya'));
    await tester.pumpAndSettle();
    expect(find.text('Buka dengan…'), findsOneWidget);
    expect(find.text('Jadikan wallpaper'), findsOneWidget);
    await tester.tap(find.text('Detail').last);
    await tester.pumpAndSettle();
    expect(find.text('Resolusi'), findsOneWidget);
    expect(find.text('4000 × 3000 piksel'), findsOneWidget);
    expect(find.text('Buka lokasi di peta'), findsOneWidget);
    await tester.tap(find.text('Buka lokasi di peta'));
    await tester.pump();
    expect(backend.actions, contains('geo'));
    await tester.tapAt(const Offset(20, 20)); // dismiss sheet
    await tester.pumpAndSettle();

    // Delete with confirmation.
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Pindahkan ke sampah?'), findsOneWidget);
    await tester.tap(find.text('Pindahkan'));
    await tester.pumpAndSettle();
    expect(backend.actions, contains('trash:i1'));
    expect(find.text('1 / 2'), findsOneWidget);
    expect(settings.isFavorite('i1'), isFalse);
  });

  testWidgets('Favorites album and settings screen including network mode',
      (tester) async {
    final (_, settings) = await _boot(tester);
    settings.setFavorites(['i2'], true);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Album'));
    await tester.pumpAndSettle();
    expect(find.text('Favorit · 1'), findsOneWidget);
    await tester.tap(find.byType(CookiePetalTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(CookiePetalTile), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.tap(find.text('Warna dinamis'));
    await tester.pumpAndSettle();
    expect(settings.dynamicColor, isFalse);

    await tester.tap(find.text('Terang'));
    await tester.pumpAndSettle();
    expect(settings.themeMode, ThemeMode.light);

    await tester.scrollUntilVisible(find.text('Mode jaringan'), 300);
    await tester.tap(find.text('Mode jaringan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hotspot HP saja'));
    await tester.pumpAndSettle();
    expect(settings.networkMode, ShareNetworkMode.hotspot);

    await tester.scrollUntilVisible(find.text('Nama domain'), 300);
    await tester.tap(find.text('Nama domain'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rumah Saya');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama tidak valid'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'galeri-rumah');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(settings.hostName, 'galeri-rumah');
    expect(find.text('http://galeri-rumah.local'), findsOneWidget);

    await tester.tap(find.text('Port'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '80');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Gunakan 1024–65535'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '8080');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(settings.port, 8080);
  });
}
