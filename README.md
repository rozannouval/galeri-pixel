# Gapix

**Buka galeri Android di browser laptop lewat Wi-Fi lokal.** Lihat foto, putar video, dan unduh banyak file sekaligus tanpa kabel, akun, atau penyimpanan cloud. Cukup pasang Gapix di HP.

**Versi 3.3 (Material 3 Expressive)** Â· Flutter + Material 3 + Dynamic Color Â· Android 10 ke atas Â· ARM64, ARMv7, dan x86-64

> [!IMPORTANT]
> Gunakan Wi-Fi pribadi yang tepercaya. Gapix memakai HTTP tanpa enkripsi. PIN, foto, dan data sesi bisa terbaca oleh pihak yang dapat memantau lalu lintas jaringan. Hindari Wi-Fi publik dan jangan membuka akses dari internet.

## Yang Baru di Versi 3.3

- **Deteksi otomatis Wi-Fi & Hotspot HP**: bisa berbagi tanpa Wi-Fi router dan tanpa data seluler (cukup nyalakan Hotspot HP). Tersedia opsi **Mode jaringan** (`Otomatis`, `Wi-Fi saja`, `Hotspot HP saja`) di Pengaturan serta badge mode aktif di sheet berbagi.
- **Photo Editor bawaan (gaya Google Photos M3 Expressive)**: Pangkas dengan handle L & rasio aspek (`Bebas`, `Asli`, `1:1`, `4:3`, `3:4`, `16:9`, `9:16`), Luruskan (`-45°` s.d. `+45°` tanpa sudut hitam), Putar 90°, Cermin horizontal, Sesuaikan (`Kecerahan`, `Kontras`, `Saturasi`, `Kehangatan`, `Sorotan`, `Bayangan`, `Vignette`), 8 Filter preset, dan Markup (`Pena`/`Stabilo`). Dirender langsung ke resolusi asli oleh native Android (`ImageEditor.java`) sehingga **Simpan salinan** selalu menyimpan seluruh hasil edit.
- **Tampilan Pemutar Video lebih bersih**: kontrol auto-hide otomatis setelah 2,8 detik saat diputar, scrubber satu baris ramping di atas gradasi tipis, opsi kecepatan/ulangi di menu ringkas, dan layar penuh lanskap sejati tanpa tertutup bilah bawah.
## Sebelumnya di Versi 3.2

- **Pemutar video bawaan**: video diputar langsung di Gapix (play/jeda, geser posisi, ±10 detik, ketuk dua kali untuk lompat, kecepatan, bisukan, ulangi, layar penuh).
- **Viewer foto/video**: aksi Bagikan, Edit, Favorit, Hapus, dan menu titik tiga berisi Detail lengkap (berkas, waktu, resolusi, EXIF kamera, eksposur, lokasi GPS, bitrate video).
- **Pengaturan**: tema, warna dinamis, ukuran grid, urutan dan pengelompokan, pemutar video, domain/port/durasi sesi Wi-Fi, izin, cache, dan tentang.
- **Domain kustom**: ubah `gapix.local` menjadi nama sendiri (mis. `rumah.local`) dan pilih port.
- **Scroll galeri diperbaiki**: tinggi baris pasti, penggeser cepat tanpa bergetar, thumbnail yang terlihat dimuat lebih dulu.
- **Mobile migrasi ke Flutter + Material 3 Expressive**: menggunakan komponen resmi Google Material 3 (`NavigationBar`, `NavigationRail` responsif, `SearchBar`, `ModalBottomSheet`, `FilledButton`, `SwitchListTile`, `SnackBar`, dan Material Type Scale).
- **Dynamic Color (Android 12+)**: palet aplikasi otomatis menyesuaikan warna wallpaper perangkat via `dynamic_color`, dengan fallback tema ungu-rose ekspresif khas Gapix.
- **Identitas visual tetap dipertahankan**: Grid galeri kustom, animasi **Cookie Morphing Selection**, **Timeline Slider** melayang di sisi kanan, dan **Photo Viewer** dengan pinch-to-zoom dan double-tap zoom.
- **Dashboard web Material 3 Expressive**: tetap ringan dengan React + token warna/shape/motion M3 Expressive (`web/design.css`), mendukung mode terang/gelap, Cookie Morphing, dan navigasi responsif (Drawer, Rail, Bottom Bar).
- **Backend tetap utuh**: `Media.java`, `Server.java`, `Share.java`, dan core Rust (`axum` + `tokio`) dipertahankan tanpa perubahan perilaku.

## Mulai dalam lima langkah

1. **Pasang di HP.** Pasang `Gapix-3.3.apk` di perangkat Android Anda. Jika Android meminta izin instalasi dari sumber tersebut, berikan hanya jika Anda memercayai sumbernya. Matikan kembali izin itu setelah selesai.
2. **Buka Gapix dan pilih izin media.** Beri akses penuh untuk menampilkan semua foto dan video lokal yang terindeks Android. Di Android 14 ke atas, Anda juga bisa memilih media tertentu.
3. **Hubungkan HP dan laptop ke Wi-Fi yang sama.** Di layar utama Gapix, ketuk **Bagikan â†’ Mulai berbagi**. Biarkan **Izinkan kelola file** nonaktif untuk percobaan pertama.
4. **Buka alamat yang muncul di HP** melalui browser laptop. Jika tertulis `http://gapix.local`, ketik alamat itu. Jika ada angka setelah nama, sertakan juga angkanya. Anda bisa memindai QR dari perangkat lain.
5. **Masukkan PIN empat digit** dari HP. Galeri terbuka otomatis setelah digit terakhir. Untuk mengakhiri akses, ketuk **Aktif â†’ Hentikan sesi** di HP.

Selama jaringan lokal mengizinkan kedua perangkat terhubung, transfer tetap berjalan tanpa akses internet. HP harus tetap menyala dan sesi harus aktif.

> [!WARNING]
> **Bagikan di layar utama membuka semua media yang diizinkan**, termasuk tangkapan layar dan foto percakapan yang muncul di galeri. Album yang sedang dibuka tidak membatasi sesi. Untuk mengirim beberapa foto saja, tahan satu foto, pilih foto lainnya, lalu ketuk **Bagikan** di bilah seleksi Android.

## Menggunakan galeri

| Tujuan | Di HP | Di browser laptop |
| --- | --- | --- |
| Melihat foto | Ketuk gambar | Klik gambar. Klik lagi untuk memperbesar |
| Memilih beberapa item | Tahan satu gambar, lalu ketuk yang lain | Klik lingkaran pada gambar, atau gunakan Ctrl+klik dan Shift+klik |
| Memilih satu tanggal | Ketuk judul tanggal | Klik lingkaran di samping tanggal |
| Membatalkan semua pilihan | Ketuk **Batalkan** saat semua item dipilih | Klik **Batalkan semua** atau tekan Ctrl+A sekali lagi |
| Melompat ke bulan lain | Seret pegangan di tepi kanan | Seret penggeser vertikal di kanan |
| Memuat perubahan terbaru | Tarik daftar ke bawah dari atas | Klik ikon muat ulang |

**Pilih semua** mencakup semua hasil dalam tampilan aktif, termasuk item di luar layar. Ketuk atau klik lagi pilihan tanggal untuk membatalkan grup tersebut.

Di laptop, gunakan tombol panah untuk berpindah foto dan Esc untuk menutup pratinjau. Penggeser horizontal mengatur ukuran gambar mini. Pilih satu file untuk mengunduhnya langsung atau pilih hingga 400 file untuk mengunduh ZIP.

## Mengelola file dari laptop

Hentikan sesi yang sedang berjalan. Di HP, ketuk **Bagikan**, aktifkan **Izinkan kelola file**, lalu mulai sesi baru. Semua perangkat yang masuk dengan PIN sesi itu mendapat hak akses yang sama.

- **Unggah** dengan tombol Unggah atau seret foto dan video ke halaman. Jika tidak ada album yang dibuka, file masuk ke `Pictures/Gapix/`.
- **Buat album** dari menu Album. Tambahkan minimal satu file agar album tersimpan setelah sesi berakhir.
- **Salin, pindahkan, ubah nama, atau hapus** melalui bilah yang muncul setelah memilih file. Jika diminta, buka Gapix di HP dan tanggapi konfirmasi Android dalam 65 detik.

> [!CAUTION]
> Di Android 10, penghapusan melalui browser bersifat permanen. Di Android 11 ke atas, Gapix meminta Android memindahkan file ke sampah sistem. Uji dengan salinan terlebih dahulu. Jika operasi massal gagal di tengah jalan, perubahan yang sudah berhasil tidak dibatalkan otomatis.

## Jika koneksi bermasalah

| Gejala | Yang bisa dicoba |
| --- | --- |
| `gapix.local` tidak ditemukan | Gunakan alamat IP lengkap pada baris **Alternatif** di HP atau pindai QR. Sebagian jaringan tidak mendukung pencarian nama lokal melalui mDNS. |
| Browser gagal membuka halaman | Ketik `http://` dan port persis seperti di HP. Gapix mencoba port 80, lalu 2026, lalu port kosong lain. Periksa apakah perangkat berada di Wi-Fi yang sama dan hindari jaringan tamu yang mengisolasi perangkat. |
| PIN ditolak | Gunakan PIN sesi terbaru, termasuk angka nol di depan. Setelah lima kesalahan berturut-turut, tunggu 60 detik. |
| Sebagian foto tidak muncul | Periksa izin foto dan video di pengaturan Android, lalu muat ulang. File privat, folder tersembunyi, dan media yang hanya ada di cloud mungkin tidak terlihat. |
| Video tidak bisa diputar | Unduh file dan buka dengan pemutar yang mendukung formatnya. |
| Sesi terputus | Mulai sesi baru dan cek ulang alamat. Sesi dibatasi dua jam dan bisa berakhir lebih awal jika Android menghentikan layanan atau jaringan berubah. |

Menutup tab browser tidak menghentikan sesi di HP. Menghentikan sesi memutus semua perangkat sekaligus. File yang sudah diunduh atau dimuat di browser bisa tetap terlihat.

## Verifikasi APK 3.3

Untuk memeriksa apakah berkas Anda sama dengan APK `Gapix-3.3.apk`, bandingkan hasil SHA-256 dengan nilai di bawah ini:

```text
33f80ea587d64c0baef557a4163ebd3d005e6185f60019ef1d8208c64cdc25cb
```

Di Windows PowerShell:

```powershell
Get-FileHash .\Gapix-3.3.apk -Algorithm SHA256
```

## Status pengujian dan laporan masalah

Lihat [catatan pengujian](TESTING.md) untuk cakupan pengujian dan batasan versi beta. Instalasi, izin media, dan koneksi Wi-Fi pada HP fisik tetap perlu diverifikasi.

<details>
<summary><strong>Untuk pengembang Â· Arsitektur dan build dari sumber</strong></summary>

Antarmuka Android memakai **Flutter** dengan `package:material_ui`, `dynamic_color`, dan `intl`. `Main.java` menghubungkan Flutter (`MethodChannel` `id.localgallery.lan/gallery`) ke `MediaStore` dan layanan foreground `Share`. Core **Rust** (`axum` + `tokio`) menangani akses jaringan LAN, PIN, dan izin sesi. Dashboard **React** dengan token CSS Material 3 Expressive dikemas dalam `android/app/src/main/assets/`. JmDNS mengumumkan nama lokal selama sesi aktif.

### Build di Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

### Build di Linux

```sh
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
bash build.sh
```

Hasil build berada di `build/app/outputs/flutter-apk/app-release.apk`. Untuk penandatanganan rilis kustom, buat `android/key.properties` yang mengarah ke keystore Anda sendiri (keduanya diabaikan oleh `.gitignore`). ID paket `id.localgallery.lan` dipertahankan untuk pembaruan dari versi sebelumnya.

Jalankan `flutter analyze` dan `flutter test` untuk memeriksa dan menguji aplikasi mobile. Setelah aset web dibuat, jalankan `python browser_test.py` dengan Playwright dan Chromium terpasang.

</details>

## Lisensi dan atribusi

Belum ada lisensi umum untuk kode asli Gapix. Komponen pihak ketiga mengikuti lisensinya masing-masing. Lihat [kumpulan lisensi](licenses/), [Apache License 2.0](web/assets/LICENSE.txt), dan [pemberitahuan atribusi](web/assets/NOTICE.txt).

Gapix adalah proyek independen dan tidak berafiliasi dengan Google.
