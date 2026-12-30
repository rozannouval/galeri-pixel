# Gapix

**Buka galeri Android di browser laptop lewat Wi-Fi lokal atau Hotspot HP.** Lihat foto, putar video, edit gambar, dan unduh banyak file sekaligus tanpa kabel, akun, atau penyimpanan cloud. Cukup pasang Gapix di HP.

**Versi 3.6.0 (Material 3 Expressive)** · Flutter + Material 3 + Dynamic Color · Android 10 ke atas · ARM64, ARMv7, dan x86-64

> [!IMPORTANT]
> Gunakan Wi-Fi pribadi atau Hotspot HP yang tepercaya. Share Live memakai HTTP tanpa enkripsi. PIN, foto, dan data sesi bisa terbaca oleh pihak yang dapat memantau lalu lintas jaringan. Hindari Wi-Fi publik dan jangan membuka akses dari internet.

## Yang baru

- **Video** — Pangkas durasi, buang satu bagian tengah, lalu atur kecerahan, kontras, saturasi, suhu, atau pilih filter. Ketuk rentang waktu untuk memasukkan detik secara presisi.
- **Audio** — Pilih musik lokal dan tentukan awal serta akhirnya. Atur suara video dan musik secara terpisah dari 0–1000%. Nilai 100% mempertahankan level masukan sebelum pembatas puncak. Musik dimulai pada awal hasil potongan.
- **Teks foto** — Pilih Edit → Teks → Tambah teks. Sesuaikan jenis huruf, ukuran, warna dan geser teks di atas foto.
- **Kolase** — Tekan lama salah satu foto, pilih 2–9 foto lalu ketuk ikon Kolase. Pilih Grid, Sorotan, Kolom atau Baris. Atur rasio, latar, jarak, dan lengkung sudut. Geser tiap foto untuk membingkai atau ketuk dua foto untuk menukar posisi.
- **Tampilan** — Bilah navigasi yang lebih ringkas tetap membulat saat berpindah tab. Liquid Glass kini mencakup Pengaturan dan Share Live. Dashboard web menyediakan pilihan Expressive, Liquid Glass dan Hutan yang tersimpan di browser.
- **Galeri** — Judul Foto, Video dan Folder lebih jelas. Logo dalam aplikasi memakai latar transparan. Ajakan memberi bintang di GitHub menghilang setelah diketuk atau ditutup.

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
Get-FileHash .\Gapix-3.6.0.apk -Algorithm SHA256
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

© 2026 **Rozan Nouval** · Proyek independen dan tidak berafiliasi dengan Google.

Jika Anda menikmati Gapix, silakan beri bintang (⭐) di repositori GitHub: https://github.com/rozannouval/galeri-pixel

Komponen pihak ketiga mengikuti lisensinya masing-masing. Lihat [kumpulan lisensi](licenses/), [Apache License 2.0](web/assets/LICENSE.txt), dan [pemberitahuan atribusi](web/assets/NOTICE.txt).
