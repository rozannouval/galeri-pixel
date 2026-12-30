const String kAppVersion = '3.9.0';
const String kAppBuild = '12';
const String kAuthorName = 'Rozan Nouval';
const String kCopyrightLine = '© 2026 Rozan Nouval · Dibuat oleh Rozan Nouval';
const String kRepoUrl = 'https://github.com/rozannouval/galeri-pixel';
const String kLatestReleaseApi =
    'https://api.github.com/repos/rozannouval/galeri-pixel/releases/latest';

/// Notes displayed once inside the "Yang Baru" bottom sheet after an update.
const List<(String title, String body)> kWhatsNewItems = [
  (
    'Buramkan foto',
    'Pilih foto di galeri atau buka satu foto, lalu ketuk Buramkan. Efek hanya berlaku di tampilan Gapix. Berkas asli dan Share Live tetap jelas.',
  ),
  (
    'Pemutar video',
    'Geser bilah waktu selebar layar. Kontrol suara, kecepatan, tangkap frame, dan layar penuh kini berada di baris terpisah.',
  ),
  (
    'Pengaturan dan izin',
    'Bagikan aplikasi, beri bintang, dan buka kebijakan privasi langsung di Pengaturan. Izin media diminta lewat dialog Android saat pertama kali digunakan.',
  ),
];
