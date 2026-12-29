import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gapix/main.dart';
import 'package:gapix/models/media_item.dart';
import 'package:gapix/services/gallery_channel.dart';
import 'package:gapix/widgets/cookie_petal_tile.dart';
import 'package:gapix/widgets/photo_viewer_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Minimal valid 1x1 PNG bytes for instant image decoding in widget tests.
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

  @override
  Future<GallerySnapshot> read() async => GallerySnapshot(
        items: items,
        allowed: true,
        full: true,
        sdkInt: 35,
      );

  @override
  Future<Uint8List> thumb(String id, {int side = 400}) async => _tinyPng;

  @override
  Future<Uint8List> file(String id, {int maxSide = 2048}) async => _tinyPng;

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> setServer({required bool start, required bool edit}) async {
    lastStart = start;
    lastEdit = edit;
    if (start) {
      currentSession = ShareSession(
        url: 'http://gapix.local:2026',
        pin: '0429',
        direct: 'http://192.168.1.25:2026',
        qrBytes: _tinyPng,
        write: edit,
      );
    } else {
      currentSession = const ShareSession();
    }
  }

  @override
  Future<ShareSession> session() async => currentSession;

  @override
  Future<void> action(String op, List<String> ids) async {
    actions.add('$op:${ids.join(",")}');
  }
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

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
    'Selection, select all, date group, search, tabs, viewer, and sharing sheet',
    (tester) async {
      final backend = FakeGalleryBackend(_sampleItems());
      await tester.pumpWidget(GapixApp(backend: backend));
      await tester.pumpAndSettle();

      // Initial gallery renders 3 media tiles.
      expect(find.byType(CookiePetalTile), findsNWidgets(3));
      expect(find.text('Gapix'), findsOneWidget);

      // Long-press selects first item and morphs tile to marked=true.
      final firstTile = find.byType(CookiePetalTile).first;
      await tester.longPress(firstTile);
      await tester.pumpAndSettle();
      expect(find.text('1 dipilih'), findsOneWidget);
      expect(tester.widget<CookiePetalTile>(firstTile).marked, isTrue);

      // Select all -> 3 dipilih, then cancel -> back to normal header.
      await tester.tap(find.text('Pilih semua'));
      await tester.pumpAndSettle();
      expect(find.text('3 dipilih'), findsOneWidget);

      await tester.tap(find.text('Batalkan'));
      await tester.pumpAndSettle();
      expect(find.text('Gapix'), findsOneWidget);

      // Tap first date header to select day group (2 items), tap again to clear.
      final dateHeaders = find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.label?.startsWith('Pilih tanggal ') ?? false),
      );
      await tester.tap(dateHeaders.first);
      await tester.pumpAndSettle();
      expect(find.text('2 dipilih'), findsOneWidget);

      await tester.tap(dateHeaders.first);
      await tester.pumpAndSettle();
      expect(find.text('Gapix'), findsOneWidget);

      // Search filters results and clearing restores them.
      await tester.tap(find.byTooltip('Cari'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'sunset');
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsOneWidget);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsNWidgets(3));

      // Navigate to Album tab -> open album -> back -> Video tab -> Galeri tab.
      await tester.tap(find.text('Album'));
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsNWidgets(2));
      expect(find.text('Camera · 2'), findsOneWidget);

      await tester.tap(find.byType(CookiePetalTile).first);
      await tester.pumpAndSettle();
      expect(find.text('Camera'), findsOneWidget);
      expect(find.byType(CookiePetalTile), findsNWidgets(2));

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Camera · 2'), findsOneWidget);

      await tester.tap(find.text('Video'));
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsOneWidget);

      await tester.tap(find.text('Galeri'));
      await tester.pumpAndSettle();
      expect(find.byType(CookiePetalTile), findsNWidgets(3));

      // Open Photo Viewer on first image, navigate next, and close.
      await tester.tap(find.byType(CookiePetalTile).first);
      await tester.pumpAndSettle();
      expect(find.byType(PhotoViewerScreen), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoViewerScreen), findsNothing);

      // Open Wi-Fi Sharing M3 ModalBottomSheet, toggle edit mode, start & stop.
      await tester.tap(find.text('Bagikan'));
      await tester.pumpAndSettle();
      expect(find.text('Bagikan via Wi-Fi'), findsOneWidget);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai berbagi'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(backend.lastStart, isTrue);
      expect(backend.lastEdit, isTrue);
      expect(find.text('http://gapix.local:2026'), findsOneWidget);
      expect(find.text('PIN 0429'), findsOneWidget);

      await tester.tap(find.text('Hentikan sesi'));
      await tester.pumpAndSettle();
      expect(backend.lastStart, isFalse);
      expect(find.text('Mulai berbagi'), findsOneWidget);

      // Cleanly close bottom sheet to cancel polling timer before exit.
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
    },
  );
}
