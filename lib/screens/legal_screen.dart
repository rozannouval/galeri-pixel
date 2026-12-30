import 'package:material_ui/material_ui.dart';

import '../constants/app_release.dart';
import '../widgets/glass.dart';

enum LegalDocKind { privacy, terms }

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.kind});

  final LegalDocKind kind;

  @override
  Widget build(BuildContext context) {
    final isPrivacy = kind == LegalDocKind.privacy;
    final title = isPrivacy ? 'Kebijakan Privasi' : 'Syarat & Ketentuan';
    final sections = isPrivacy ? _privacySections : _termsSections;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GlassMode.of(context) ? Colors.transparent : null,
        title: Text(title),
      ),
      body: GlassBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            GlassPanel(
              radius: 22,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Gapix v$kAppVersion · Berlaku sejak 30 Desember 2026',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            for (final (heading, body) in sections)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassPanel(
                  radius: 20,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          heading,
                          style: textTheme.titleMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          body,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurface,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                kCopyrightLine,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const List<(String, String)> _privacySections = [
  (
    '1. Prinsip Lokal & Tanpa Cloud',
    'Gapix dirancang 100% lokal (offline-first). Seluruh foto, video, favorit, '
        'pengaturan tampilan, dan daftar media terkunci di Brankas disimpan hanya '
        'di perangkat Anda. Kami tidak mengunggah media ke server mana pun.',
  ),
  (
    '2. Tanpa Pelacakan & Tanpa Iklan',
    'Gapix tidak menyertakan SDK analitik pihak ketiga, pelacak perilaku, atau iklan. '
        'Tidak ada akun, pendaftaran, maupun pengumpulan identitas pribadi.',
  ),
  (
    '3. Share Live (Jaringan Lokal)',
    'Saat Anda menyalakan Share Live, server sementara berjalan langsung di HP Anda '
        'pada jaringan Wi-Fi atau Hotspot lokal dengan PIN 4 digit. Komunikasi memakai '
        'HTTP tanpa enkripsi, sehingga hanya boleh digunakan di jaringan pribadi yang tepercaya.',
  ),
  (
    '4. Brankas & Biometrik',
    'Autentikasi biometrik atau kunci perangkat sepenuhnya ditangani oleh sistem Android. '
        'Gapix tidak pernah membaca atau menyimpan sidik jari, data wajah, maupun PIN layar HP Anda.',
  ),
  (
    '5. Pengecekan Pembaruan Opsional',
    'Jika fitur cek pembaruan otomatis diaktifkan, aplikasi menghubungi API publik GitHub '
        'Releases maksimal 1 kali sehari hanya untuk membandingkan nomor versi. Anda dapat '
        'mematikannya kapan saja di Pengaturan.',
  ),
  (
    '6. Izin Perangkat',
    '• Foto & Video: menampilkan, mengedit, dan memindahkan media lokal.\n'
        '• Lokasi Media (opsional): membaca koordinat GPS dari metadata EXIF untuk tampilan Detail.\n'
        '• Notifikasi (opsional): menampilkan status saat sesi Share Live aktif.',
  ),
];

const List<(String, String)> _termsSections = [
  (
    '1. Penggunaan Aplikasi',
    'Gapix adalah aplikasi galeri Android sumber terbuka karya $kAuthorName. '
        'Dengan menggunakan aplikasi ini, Anda menyetujui ketentuan penggunaan berikut.',
  ),
  (
    '2. Tanggung Jawab Data & Penghapusan',
    'Tindakan seperti menghapus, memindahkan folder, atau menimpa/mengedit berkas dilakukan '
        'melalui izin MediaStore Android. Pastikan Anda selalu menyimpan cadangan untuk media penting.',
  ),
  (
    '3. Keamanan Jaringan Share Live',
    'Karena Share Live menggunakan HTTP lokal tanpa enkripsi, Anda bertanggung jawab untuk '
        'mengaktifkannya hanya di Wi-Fi pribadi atau Hotspot HP dan menghentikan sesi setelah selesai.',
  ),
  (
    '4. Brankas Media Sensitif',
    'Brankas menyembunyikan media sensitif dari tampilan galeri dan Share Live Gapix dengan '
        'perlindungan biometrik/kunci perangkat. Berkas fisik tetap berada di penyimpanan perangkat '
        'dan dapat terlihat oleh aplikasi pengelola berkas sistem yang memiliki izin media penuh.',
  ),
  (
    '5. Batasan Jaminan',
    'Aplikasi disediakan "sebagaimana adanya" tanpa jaminan tersurat maupun tersirat. '
        'Pembuat aplikasi tidak bertanggung jawab atas kehilangan data atau gangguan jaringan lokal.',
  ),
  (
    '6. Kode Sumber & Atribusi',
    'Kode sumber Gapix tersedia di GitHub ($kRepoUrl). Dependensi pihak ketiga tetap tunduk '
        'pada lisensinya masing-masing (lihat menu Lisensi sumber terbuka). Gapix bukan aplikasi '
        'resmi Google LLC.',
  ),
];
