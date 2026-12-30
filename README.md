# Gapix

**Buka galeri Android di browser laptop lewat Wi-Fi lokal atau Hotspot HP.** Lihat foto, putar video, edit gambar, dan unduh banyak file sekaligus tanpa kabel, akun, atau penyimpanan cloud. Cukup pasang Gapix di HP.

**Versi 4.2.0 (Material 3 Expressive)** · Flutter + Material 3 + Dynamic Color · Android 10 ke atas · ARM64, ARMv7, dan x86-64

> [!IMPORTANT]
> Gunakan Wi-Fi pribadi atau Hotspot HP yang tepercaya. Share Live memakai HTTP tanpa enkripsi. PIN, foto, dan data sesi bisa terbaca oleh pihak yang dapat memantau lalu lintas jaringan. Hindari Wi-Fi publik dan jangan membuka akses dari internet.

## Yang baru di 4.2.0

- **Penguatan keamanan lokal (100% tanpa server)**: PIN **4 digit** tetap praktis dan kini dilindungi *auto-lockout* setelah 25 percobaan salah, pencabutan token sesi di sisi server saat `/logout` + *idle timeout* 30 menit, perbandingan *constant-time* (`ct_eq` / `MessageDigest.isEqual`), batas ukuran upload (`1 GB`) dan `/zip` (`200` file / `2 GB`), sinkronisasi `lockedIds` & `favorites` secara langsung ke sesi Share Live, `FLAG_SECURE` di Brankas & layar terkunci, auto-bersih `cache/clipboard/` & `cache/motion/`, serta validasi ketat domain HTTPS GitHub.
- **Folder Favorit di Web Share Live**: folder **Favorit** permanen kini tampil di sidebar & tab **Folder** pada dashboard web (lengkap dengan ikon hati di item favorit).
- **Urutan & hapus folder di aplikasi**: folder yang baru dibuat otomatis tampil paling atas (di bawah **Favorit**) dan dapat dihapus langsung lewat ikon hapus atau tekan lama pada kartu/header folder.
- **Redesign Liquid Glass mode terang (App & Web)**: efek kaca frosted optik putih-perak bersih dengan tepi hairline halus, bayangan lembut, dan kontras teks tajam (menggantikan gradasi pastel lama).

## Sebelumnya di 4.1.0

- **Perbaikan Replay video & kontrol tepat di tengah**: Replay saat video selesai kini memutar ulang dengan mulus tanpa tersangkut loading terus, tombol putar / ±10 dtk tepat di tengah layar, serta opsi **Kecepatan putar** & **Ulangi video** pindah ke menu titik tiga (`⋮`).
- **Menu preview foto lebih ringkas**: opsi **Buramkan foto** / **Perjelas foto** dipindahkan ke menu titik tiga (`⋮`).
- **Sambutan GitHub rata tengah (tanpa tombol tutup)**: tampilan menyambut yang menyatu dengan latar tab utama dan tertutup otomatis setelah pengguna mengetuk **Beri Star di GitHub**.
- **Navbar tetap tampil & bilah seleksi mengikuti tema**: bottom bar tidak lagi menghilang saat menggulir, bilah seleksi ikut memakai efek **Liquid Glass** bila aktif, logo **Gapix** tetap tampil di semua tab utama (judul tab pindah ke konten), dan posisi item tidak melompat saat tekan lama.
- **Folder Favorit permanen, buat folder & tampilan Daftar**: folder **Favorit** dengan ikon hati selalu tampil walau kosong, bisa buat folder baru langsung dari tab **Folder** dan menambahkan/memindahkan media, serta opsi tampilan **Grid** atau **Daftar**.
- **Grid Sorotan, pengelompokan & urutan lengkap**: tambahan tata letak grid **Sorotan** (1 foto besar di antara item kecil), pengelompokan **Per hari / minggu / bulan / tahun**, serta urutan **A–Z / Z–A / Terbesar / Terkecil**.
- **Copyright bahasa Inggris**: diperbarui menjadi `© 2026 Rozan Nouval. All rights reserved.`.

## Sebelumnya di 4.0.0

- **Splash screen mulus tanpa kedip**: `HomeScreen` tidak lagi di-unmount saat animasi splash berakhir sehingga galeri tampil mulus tanpa refresh singkat.
- **Kunci aplikasi opsional (Biometrik / Kunci perangkat)**: aktifkan di **Pengaturan → Keamanan → Kunci galeri saat dibuka**. Galeri akan terkunci otomatis saat dibuka kembali setelah ditinggalkan di latar belakang lebih dari 10 detik.
- **Pemutar video lebih rapi**: gradasi bawah menyatu mulus hingga tepi layar tanpa potongan gelap, serta bilah kontrol 2 baris ringkas dan nyaman di layar sempit maupun lanskap.
- **Live Photo otomatis putar sekali**: saat pertama kali dibuka, Live Photo otomatis berputar satu kali lalu kembali ke foto asli yang tajam (ketuk tombol **LIVE** untuk memutar ulang). Foto yang diburamkan tetap terlindungi.
- **Editor foto & video M3 Expressive tanpa border putih**: desain ulang lebih responsif (`RepaintBoundary`), bar transformasi cepat fokus di tab **Pangkas**, dan seluruh opsi aktif ditandai warna tonal + morphing sudut tanpa garis tepi putih.
- **Persiapan awal 5 langkah**: tambahan slide izin **Notifikasi** lengkap dengan animasi vektor M3 Expressive, penghapusan tombol **Lewati**, serta ajakan **Suka dengan proyek ini?** tanpa label "(Opsional)".
- **Polish navbar, header & Pengaturan**: navbar melayang otomatis tersembunyi saat menggulir ke bawah, tombol Cari/Pengaturan tonal lebih rapi, titik indikator hijau pada **Live aktif**, header tanggal modern tanpa serif, serta kartu **Suka menggunakan Gapix?** di Pengaturan dengan logo **GitHub** dan ikon **Bintang**.

## Sebelumnya di 3.9.0

- Tekan lama satu foto dan pilih foto lainnya, lalu ketuk **Buramkan gambar**. Ketuk **Perjelas** saat melihat foto untuk membatalkannya. Pilihan tersimpan saat Gapix ditutup.
- **Sampah** kini berada di ujung kanan bilah seleksi. Pada Android 10, tombol ini tetap bertuliskan **Hapus**.
- Slider video memakai satu baris penuh. Waktu putar dan tombol tambahan berada di bawahnya.
- Pengaturan menampilkan judul singkat dan ikon tanpa latar. Bagikan aplikasi, tautan GitHub, dan Kebijakan Privasi dapat dibuka langsung.
- Saat pemasangan baru, slide izin foto dan video meminta akses lewat dialog Android.

**Saat merekam layar**, aktifkan buram sebelum mulai merekam. Efek ini hanya menyamarkan pratinjau di Gapix. Berkas asli, hasil berbagi, dan tampilan Share Live tetap jelas. Untuk membagikan gambar yang sudah diburamkan, gunakan alat Buramkan di editor foto lalu bagikan salinan hasil edit.

## Sebelumnya di 3.8.0

- **Dashboard Web Share Live** — Perbaikan z-index dropdown tema agar selalu dapat diklik, aksi **Ubah nama / Salin / Pindah / Hapus** langsung di tampilan satu gambar, dan desain ulang kartu **Folder** pada sidebar dengan scrollbar halus serta badge jumlah.
- **Pengaturan Ringkas, Brankas & Legal** — Halaman Pengaturan disusun menjadi 6 kategori (*Tampilan*, *Galeri & Media*, *Keamanan & Brankas*, *Share Live*, *Izin & Penyimpanan*, *Tentang & Bantuan*), dilengkapi **Kebijakan Privasi**, **Syarat & Ketentuan**, **Bagikan Aplikasi**, serta **Brankas Terkunci** dengan autentikasi biometrik / kunci perangkat.
- **Live Photo, GIF, Screenshot Video & Replay** — Pratinjau **Live / Motion Photo** dan **GIF / WebP animasi**, tombol **tangkap frame video resolusi penuh**, perbaikan tombol **replay** saat video selesai, dan opsi **Salin ke clipboard** (jika perangkat mendukung).
- **Editor Foto & Video M3 Adaptif + Buramkan** — Editor foto dan video kini sepenuhnya mengikuti tema pengguna (Terang, Gelap, Expressive, Liquid Glass, Hutan) dengan fitur baru **Buramkan** (*Seluruh foto*, *Fokus radial*, dan *Kuas buram*).
- **Seleksi Cepat, Splash Ikon & Onboarding Baru** — Tekan-dan-geser untuk memilih banyak foto sekaligus, tombol **Hapus/Sampah** menjadi sorotan utama, transisi splash mulus hanya ikon Gapix (tanpa teks), serta 4 slide onboarding dengan ilustrasi animasi M3 Expressive kustom dan izin media wajib di slide ke-2.

## Catatan ekspor

Video disimpan sebagai salinan MP4 (H.264, sisi panjang maksimal 1920 piksel, audio AAC stereo jika ada) di Movies/Gapix. Kolase disimpan sebagai JPEG dengan sisi panjang 2048 piksel di Pictures/Gapix. Pratinjau menjaga rasio volume kedua trek. Penguatan dan pembatas puncak diterapkan saat ekspor. Penguatan tinggi dapat memperjelas bising atau distorsi yang sudah ada. Periksa hasil sebelum berbagi.

## Sebelumnya di Versi 3.3

- **Deteksi otomatis Wi-Fi & Hotspot HP**: bisa berbagi tanpa Wi-Fi router dan tanpa data seluler (cukup nyalakan Hotspot HP). Tersedia opsi **Mode jaringan** (`Otomatis`, `Wi-Fi saja`, `Hotspot HP saja`) di Pengaturan serta badge mode aktif di sheet berbagi.
- **Photo Editor bawaan (gaya Google Photos M3 Expressive)**: Pangkas dengan handle L & rasio aspek (`Bebas`, `Asli`, `1:1`, `4:3`, `3:4`, `16:9`, `9:16`), Luruskan (`-45°` s.d. `+45°` tanpa sudut hitam), Putar 90°, Cermin horizontal, Sesuaikan (`Kecerahan`, `Kontras`, `Saturasi`, `Kehangatan`, `Sorotan`, `Bayangan`, `Vignette`), 8 Filter preset, dan Markup (`Pena`/`Stabilo`). Dirender langsung ke resolusi asli oleh native Android (`ImageEditor.java`) sehingga **Simpan salinan** selalu menyimpan seluruh hasil edit.
- **Pemutar video bawaan & viewer lengkap**: kontrol play/jeda, geser posisi, ±10 dtk, kecepatan, ulangi, layar penuh lanskap, aksi Bagikan/Edit/Favorit/Hapus, serta menu titik tiga berisi Detail lengkap (berkas, waktu, resolusi, EXIF kamera, eksposur, lokasi GPS, bitrate video).

## Mulai dalam lima langkah

1. **Pasang di HP.** Unduh dan pasang APK terbaru dari halaman **Releases** GitHub. Jika Android meminta izin instalasi dari sumber tersebut, berikan hanya jika Anda memercayai sumbernya, lalu matikan kembali setelah selesai.
2. **Buka Gapix dan pilih izin media.** Beri akses penuh untuk menampilkan semua foto dan video lokal yang terindeks Android. Di Android 14 ke atas, Anda juga bisa memilih media tertentu.
3. **Hubungkan HP dan laptop ke Wi-Fi yang sama** (atau nyalakan **Hotspot HP**, bahkan tanpa data seluler). Di layar utama Gapix, ketuk **Share Live → Mulai Share Live**. Biarkan **Izinkan kelola file** nonaktif untuk percobaan pertama.
4. **Buka alamat yang muncul di HP** melalui browser laptop atau pindai QR.
5. **Masukkan PIN empat digit** dari HP. Galeri terbuka otomatis setelah digit terakhir. Untuk mengakhiri akses, ketuk **Live aktif → Hentikan Share Live**.

## Menggunakan galeri

| Tujuan | Di HP | Di browser laptop |
| --- | --- | --- |
| Berpindah tab | Geser layar kiri/kanan atau ketuk pil **Galeri / Foto / Video / Album** | Klik tab di sidebar/rail/bar bawah |
| Melihat foto / video | Ketuk item | Klik item (klik lagi untuk zoom foto) |
| Memilih beberapa item | Tahan satu gambar, lalu ketuk yang lain | Klik lingkaran pada gambar, atau Ctrl+klik / Shift+klik |
| Memindahkan ke folder | Pilih item → ikon pindah folder (atau menu `⋮` di viewer) | Pilih item → ikon pindah di bilah seleksi |
| Memilih satu tanggal | Ketuk judul tanggal | Klik lingkaran di samping tanggal |
| Melompat ke bulan lain | Seret pegangan di tepi kanan | Seret penggeser vertikal di kanan |
| Memuat perubahan terbaru | Tarik daftar ke bawah dari atas | Klik ikon muat ulang |

## Verifikasi APK

Bandingkan SHA-256 berkas yang diunduh dengan nilai yang tercantum di GitHub Releases.

```powershell
Get-FileHash .\Gapix-4.2.0.apk -Algorithm SHA256
```

## Status pengujian

Lihat [catatan pengujian](TESTING.md) untuk cakupan pengujian dan batasan versi.

<details>
<summary><strong>Untuk pengembang · Arsitektur dan build dari sumber</strong></summary>

Antarmuka Android memakai **Flutter** (`package:material_ui`, `dynamic_color`, `intl`, `video_player`, `shared_preferences`). `Main.java` menghubungkan Flutter (`MethodChannel` `id.localgallery.lan/gallery`) ke `MediaStore`, `ImageEditor`, `ExifInterface`, dan layanan foreground `Share`. Core **Rust** (`axum` + `tokio`) menangani akses jaringan LAN/Hotspot, PIN, dan izin sesi. Dashboard **React** dengan token CSS Material 3 Expressive dikemas dalam `android/app/src/main/assets/`. JmDNS mengumumkan nama lokal selama sesi Wi-Fi aktif.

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

</details>

## Lisensi dan pembuat

© 2026 **Rozan Nouval**. All rights reserved. · Independent project, not affiliated with Google.

Jika Anda menikmati Gapix, silakan beri bintang (⭐) di repositori GitHub: https://github.com/rozannouval/galeri-pixel

Komponen pihak ketiga mengikuti lisensinya masing-masing. Lihat [kumpulan lisensi](licenses/), [Apache License 2.0](web/assets/LICENSE.txt), dan [pemberitahuan atribusi](web/assets/NOTICE.txt).
