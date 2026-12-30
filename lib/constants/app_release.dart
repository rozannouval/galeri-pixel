const String kAppVersion = '3.8.0';
const String kAppBuild = '11';
const String kAuthorName = 'Rozan Nouval';
const String kCopyrightLine = '© 2026 Rozan Nouval · Dibuat oleh Rozan Nouval';
const String kRepoUrl = 'https://github.com/rozannouval/galeri-pixel';
const String kLatestReleaseApi =
    'https://api.github.com/repos/rozannouval/galeri-pixel/releases/latest';

/// Notes displayed once inside the "Yang Baru" bottom sheet after an update.
const List<(String title, String body)> kWhatsNewItems = [
  (
    'Pengaturan ringkas, Brankas & Legal',
    'Menu Pengaturan kini dikelompokkan rapi dengan sub-halaman, dilengkapi Kebijakan Privasi, Syarat & Ketentuan, Bagikan Aplikasi, serta Brankas Media Terkunci (biometrik / kunci perangkat).',
  ),
  (
    'Live Photo, GIF, Screenshot Video & Replay',
    'Dukungan pratinjau Live/Motion Photo dan GIF animasi, tangkap frame video resolusi penuh, perbaikan tombol replay, dan salin gambar ke clipboard jika perangkat mendukung.',
  ),
  (
    'Editor M3 adaptif tema & Fitur Buramkan',
    'Editor foto dan video kini mengikuti tema terang/gelap/Liquid Glass/Hutan Anda secara penuh, lengkap dengan fitur Buramkan (seluruh foto, fokus radial, dan kuas buram).',
  ),
  (
    'Seleksi geser, Onboarding baru & Web fixes',
    'Pilih banyak foto cukup tekan-dan-geser dengan tombol Sampah/Hapus disorot, onboarding ilustrasi animasi dengan izin wajib di slide 2, transisi splash ikon mulus tanpa teks, dan perbaikan dropdown/sidebar/aksi hapus di Web.',
  ),
];
