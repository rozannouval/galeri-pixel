const String kAppVersion = '3.4.0';
const String kAppBuild = '7';
const String kAuthorName = 'Rozan Nouval';
const String kCopyrightLine = '© 2026 Rozan Nouval · Dibuat oleh Rozan Nouval';
const String kRepoUrl = 'https://github.com/rozannouval/galeri-pixel';
const String kLatestReleaseApi =
    'https://api.github.com/repos/rozannouval/galeri-pixel/releases/latest';

/// Notes displayed once inside the "Yang Baru" bottom sheet after an update.
const List<(String title, String body)> kWhatsNewItems = [
  (
    'Navigasi melayang & geser halaman',
    'Bottom bar kini melayang modern dengan indikator aktif yang bergeser halus. '
        'Cukup geser layar ke kiri atau kanan untuk berpindah antara Galeri, Foto, Video, dan Album.',
  ),
  (
    'Tab Foto & Video terpisah',
    'Akses khusus foto saja atau video saja langsung dari navigasi utama, '
        'serta bar atas dan bawah otomatis tersembunyi saat menggulir.',
  ),
  (
    'Share Live & pindah folder',
    'Fitur berbagi Wi-Fi/Hotspot kini bernama Share Live. '
        'Anda juga bisa memindahkan foto dan video ke folder lain langsung dari aplikasi.',
  ),
  (
    'Perbaikan Markup & Video Player',
    'Coretan pena dan stabilo di editor foto kini tampil langsung dan tersimpan sempurna. '
        'Pemutar video dirombak agar lebih responsif, halus, dan tidak menghalangi.',
  ),
  (
    'Logo baru & cek pembaruan',
    'Logo Aperture-G baru (mendukung ikon bertema Android 13+) serta notifikasi pembaruan '
        'opsional dari GitHub yang hemat kuota dan tetap nyaman dipakai offline.',
  ),
];
