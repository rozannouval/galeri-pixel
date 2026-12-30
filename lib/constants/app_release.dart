const String kAppVersion = '4.0.0';
const String kAppBuild = '13';
const String kAuthorName = 'Rozan Nouval';
const String kCopyrightLine = '© 2026 Rozan Nouval · Dibuat oleh Rozan Nouval';
const String kRepoUrl = 'https://github.com/rozannouval/galeri-pixel';
const String kLatestReleaseApi =
    'https://api.github.com/repos/rozannouval/galeri-pixel/releases/latest';

/// Notes displayed once inside the "Yang Baru" bottom sheet after an update.
const List<(String title, String body)> kWhatsNewItems = [
  (
    'Splash & kunci aplikasi',
    'Transisi splash screen kini mulus tanpa berkedip atau memuat ulang galeri. '
    'Aktifkan Kunci galeri saat dibuka di Pengaturan → Keamanan untuk proteksi biometrik.',
  ),
  (
    'Pemutar video & Live Photo',
    'Gradasi dan kontrol pemutar video diperbaiki agar menyatu rapi tanpa celah. '
    'Live Photo kini otomatis berputar sekali saat pertama dibuka dan kembali ke foto asli.',
  ),
  (
    'Editor & tampilan M3 Expressive',
    'Editor foto dan video tampil lebih bersih tanpa border putih pada item aktif, '
    'bar transformasi fokus di tab Pangkas, navbar melayang tersembunyi otomatis saat menggulir, '
    'dan header tanggal lebih modern.',
  ),
  (
    'Persiapan awal & GitHub',
    'Onboarding kini memiliki slide izin Notifikasi (5 langkah tanpa tombol Lewati). '
    'Bagian Suka menggunakan Gapix di Pengaturan kini menampilkan logo GitHub dan ikon bintang.',
  ),
];
