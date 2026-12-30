<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="96" alt="Ikon Aplikasi Gapix" />
</p>

<h1 align="center">Gapix</h1>

<p align="center">
  <strong>Galeri Android pribadi yang cepat, bersih, dan bisa dibuka langsung dari laptop tanpa kabel, tanpa akun, dan tanpa cloud.</strong>
</p>

<p align="center">
  <a href="https://github.com/rozannouval/galeri-pixel/releases/latest"><b>Unduh APK Terbaru (v4.3.0)</b></a> ·
  Android 10+ (ARM64, ARMv7, x86-64) ·
  Gratis & Open Source
</p>

---

## Kenapa pakai Gapix?

Bosan mengirim foto ke laptop lewat chat yang menurunkan kualitas, atau repot colok kabel setiap kali butuh memindahkan gambar? **Gapix** hadir untuk bikin hidup lebih simpel — foto dan video Anda tetap 100% di HP, tampil elegan seperti galeri bawaan Pixel, dan langsung bisa dibuka di browser laptop dalam hitungan detik.

- **Privasi penuh, nol cloud** — Tidak perlu login, tidak ada server pihak ketiga, tidak ada foto yang diunggah ke internet. Semua tetap di perangkat Anda.
- **Share Live instan (Wi-Fi & Hotspot HP)** — Cukup scan QR dan masukkan PIN 4 digit dari laptop. Bahkan **tanpa kuota internet**, cukup nyalakan Hotspot HP dan browser laptop langsung terhubung.
- **Brankas biometrik & Sampah lengkap** — Sembunyikan media sensitif di balik sidik jari/kunci layar (dilindungi `FLAG_SECURE`), buramkan pratinjau foto kapan saja tanpa mengubah file asli, serta lihat, pulihkan, atau hapus permanen item di **Sampah**.
- **Editor foto & video bawaan** — Pangkas, luruskan, putar, filter, penyesuaian warna, blur radial/kuas, markup, teks dengan font populer media sosial, potong video, hingga tambah musik lokal.
- **Tampilan Material 3 Expressive & Liquid Glass** — Pilih gaya **Expressive** (warna dinamis mengikuti wallpaper), **Liquid Glass** (kaca frosted terang & gelap), atau **Hutan**, lengkap dengan tata letak grid **Standar** maupun **Sorotan** (mosaik) dan tampilan folder **Grid / Daftar**.
- **Ringan & nyaman dipakai** — Live Photo otomatis berputar sekali saat dibuka, pemutar video responsif dengan tangkap frame resolusi penuh, navbar melayang halus, dan cek pembaruan opsional langsung ke GitHub Releases.

---

## Yang Baru di v4.3.0

- **Halaman Sampah (Trash)** — Lihat foto & video yang sudah masuk sampah (Android 11+), **pulihkan** kembali ke galeri, atau **hapus permanen** / **kosongkan sampah** dengan konfirmasi sistem Android.
- **Tampilan dalam folder lebih lega** — Bar atas folder kini fokus menampilkan judul ringkas, pencarian, dan menu `⋮` berisi **Tambah item**, **Detail folder** (lokasi, jumlah foto/video, total ukuran, rentang tanggal), dan **Hapus folder**. Tekan lama di daftar folder tidak lagi memicu dialog hapus secara tiba-tiba.
- **Durasi Share Live lebih aman & transparan** — Durasi bawaan menjadi **30 menit** dengan pilihan **10 menit**, **30 menit**, **1 jam**, **2 jam**, atau **Kustom** (5–1440 menit), lengkap dengan **penghitung waktu aktif & sisa waktu** secara langsung.
- **Validasi unggah khusus gambar di Web** — Upload lewat browser Share Live kini menolak file non-gambar seperti PDF atau dokumen lain.
- **Kartu pratinjau visual di Pengaturan** — Pilihan **Ukuran grid**, **Tata letak grid (Standar / Sorotan)**, dan **Tampilan folder (Grid / Daftar)** kini dilengkapi ilustrasi mini agar lebih mudah dipahami.
- **Liquid Glass mode terang lebih nyata & perbaikan splash screen** — Latar bias cahaya halus agar efek kaca frosted terlihat jelas di aplikasi maupun web, perbaikan posisi animasi splash saat membuka ulang aplikasi dari latar belakang, serta tampilan sambutan GitHub dengan logo Gapix dan deskripsi utuh.

> [!IMPORTANT]
> **Tips keamanan:** Gunakan Wi-Fi pribadi atau Hotspot HP sendiri saat mengaktifkan **Share Live**. Koneksi memakai HTTP lokal tanpa enkripsi; hindari Wi-Fi publik. Gapix sudah dilengkapi PIN 4 digit dengan jeda 60 detik tiap 5 percobaan salah, *auto-lockout* di 25 salah, pencabutan sesi di server saat keluar, dan sinkronisasi Brankas otomatis.

---

## Cara mulai (kurang dari 1 menit)

1. **Unduh & pasang APK** dari [GitHub Releases](https://github.com/rozannouval/galeri-pixel/releases/latest).
2. **Ikuti panduan awal** untuk mengizinkan akses foto, video, dan notifikasi sesi.
3. **Nyalakan Share Live** dari tombol di kanan atas saat HP dan laptop berada di Wi-Fi yang sama — atau cukup nyalakan **Hotspot HP** (tanpa perlu paket data).
4. **Scan QR / buka alamat** di browser laptop dan ketik **PIN 4 digit** yang tampil di HP.
5. **Selesai!** Foto, video, dan folder **Favorit** langsung terbuka dengan kualitas asli. Tekan **Hentikan Share Live** bila sudah selesai.

## Verifikasi berkas APK

Pastikan berkas unduhan utuh dengan mencocokkan nilai SHA-256 pada halaman rilis:

```powershell
Get-FileHash .\Gapix-4.3.0.apk -Algorithm SHA256
```

## Status pengujian & detail teknis

Lihat [catatan pengujian](TESTING.md) untuk cakupan uji.

<details>
<summary><strong>Untuk pengembang · Arsitektur & build dari sumber</strong></summary>

- **UI Android**: Flutter (`package:material_ui`, `dynamic_color`, `intl`, `video_player`, `shared_preferences`).
- **Native Android**: Java (`Main.java`, `Media.java`, `Server.java`, `Share.java`, `ImageEditor.java`) untuk `MediaStore`, `BiometricPrompt`, `FLAG_SECURE`, `EXIF`, dan layanan foreground `Share`.
- **LAN Core**: Rust (`axum` + `tokio`) memisahkan listener jaringan LAN dari adapter loopback `127.0.0.1` dengan proteksi CSRF, *constant-time check*, *idle timeout*, dan *auto-lockout*.
- **Dashboard Web**: React + token CSS Material 3 Expressive & Liquid Glass yang dikemas ke dalam `android/app/src/main/assets/`.

```powershell
# Windows
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

```sh
# Linux
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
bash build.sh
```

</details>

---

<p align="center">
  Suka dengan Gapix? Beri bintang ⭐ di repositori ini:
  <a href="https://github.com/rozannouval/galeri-pixel">github.com/rozannouval/galeri-pixel</a>
</p>

<p align="center">
  <sub>© 2026 <strong>Rozan Nouval</strong>. All rights reserved. · Proyek independen dan tidak berafiliasi dengan Google.</sub>
</p>
