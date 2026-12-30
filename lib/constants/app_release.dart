const String kAppVersion = '4.1.0';
const String kAppBuild = '14';
const String kAuthorName = 'Rozan Nouval';
const String kCopyrightLine = '© 2026 Rozan Nouval. All rights reserved.';
const String kRepoUrl = 'https://github.com/rozannouval/galeri-pixel';
const String kLatestReleaseApi =
    'https://api.github.com/repos/rozannouval/galeri-pixel/releases/latest';

/// Notes displayed once inside the "Yang Baru" bottom sheet after an update.
const List<(String title, String body)> kWhatsNewItems = [
  (
    'Pemutar video & menu preview lebih rapi',
    'Replay video kini otomatis memutar ulang dengan mulus tanpa loading terus. '
    'Tombol putar dan ±10 detik berada tepat di tengah layar. Kecepatan, ulangi video, '
    'dan Buramkan foto dipindahkan ke menu titik tiga (⋮).',
  ),
  (
    'Folder Favorit permanen & buat folder baru',
    'Folder Favorit kini selalu tampil dengan ikon hati walau masih kosong. '
    'Buat folder baru langsung dari tab Folder, pilih tampilan Grid atau Daftar, '
    'dan tambahkan atau pindahkan foto dengan mudah.',
  ),
  (
    'Grid Sorotan, pengelompokan & urutan lengkap',
    'Tambahan tata letak grid Sorotan (1 foto besar di antara item kecil), '
    'pengelompokan per hari, minggu, bulan, dan tahun, serta urutan A–Z, Z–A, '
    'ukuran terbesar, dan ukuran terkecil.',
  ),
  (
    'Navigasi, seleksi & sambutan GitHub',
    'Navbar bawah tetap terlihat saat menggulir, bilah seleksi kini mengikuti tema '
    '(termasuk Liquid Glass), posisi grid tidak lagi melompat saat memilih item, '
    'logo Gapix tetap hadir di semua tab utama, dan sambutan GitHub tampil rata tengah.',
  ),
];
