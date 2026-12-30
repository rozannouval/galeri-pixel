const String kAppVersion = '4.3.0';
const String kAppBuild = '16';
const String kAuthorName = 'Rozan Nouval';
const String kCopyrightLine = '© 2026 Rozan Nouval. All rights reserved.';
const String kRepoUrl = 'https://github.com/rozannouval/galeri-pixel';
const String kLatestReleaseApi =
    'https://api.github.com/repos/rozannouval/galeri-pixel/releases/latest';

/// Notes displayed once inside the "Yang Baru" bottom sheet after an update.
const List<(String title, String body)> kWhatsNewItems = [
  (
    'Halaman Sampah (Trash)',
    'Lihat semua foto dan video di sampah (Android 11+), pulihkan kembali ke galeri, '
    'atau hapus permanen / kosongkan sampah langsung dari aplikasi.',
  ),
  (
    'Menu folder lebih rapi & Detail folder',
    'Di dalam folder, bar atas kini fokus pada judul ringkas, pencarian, dan menu titik tiga '
    '(Tambah item, Detail folder, dan Hapus folder) tanpa tombol Pengaturan atau Share Live.',
  ),
  (
    'Share Live 30 menit, Kustom & Timer aktif',
    'Durasi bawaan Share Live kini 30 menit dengan pilihan 10 menit, 30 menit, 1 jam, 2 jam, '
    'atau Kustom. Pantau lama sesi aktif dan sisa waktu secara langsung.',
  ),
  (
    'Liquid Glass terang, kartu visual & upload Web',
    'Efek kaca frosted mode terang lebih nyata di aplikasi dan web, pengaturan grid/folder '
    'dilengkapi ilustrasi visual, splash resume lebih presisi, dan upload Web khusus gambar.',
  ),
];
