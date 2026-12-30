const String kAppVersion = '4.2.0';
const String kAppBuild = '15';
const String kAuthorName = 'Rozan Nouval';
const String kCopyrightLine = '© 2026 Rozan Nouval. All rights reserved.';
const String kRepoUrl = 'https://github.com/rozannouval/galeri-pixel';
const String kLatestReleaseApi =
    'https://api.github.com/repos/rozannouval/galeri-pixel/releases/latest';

/// Notes displayed once inside the "Yang Baru" bottom sheet after an update.
const List<(String title, String body)> kWhatsNewItems = [
  (
    'Penguatan keamanan lokal (tanpa server)',
    'Share Live tetap praktis dengan PIN 4 digit, kini dilindungi pencabutan sesi di server saat keluar, '
    'auto-lockout setelah 25 percobaan salah, pemeriksaan constant-time, batas ukuran upload/ZIP, '
    'dan sinkronisasi Brankas secara langsung. Brankas & layar kunci dilindungi FLAG_SECURE.',
  ),
  (
    'Folder Favorit di Web & hapus folder',
    'Dashboard Web Share Live kini memiliki folder Favorit khusus di sidebar dan tab Folder '
    'lengkap dengan tanda hati. Di aplikasi, folder baru tampil paling atas dan dapat dihapus '
    'dengan mudah langsung dari kartu atau header folder.',
  ),
  (
    'Liquid Glass mode terang baru',
    'Tampilan Liquid Glass mode terang di aplikasi dan web didesain ulang dengan efek kaca '
    'frosted optik putih bersih, tepi hairline tajam, bayangan lembut, dan kontras teks jernih.',
  ),
];
