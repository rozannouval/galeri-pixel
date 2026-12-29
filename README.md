# Gapix

**Buka galeri Android di browser laptop lewat Wi-Fi lokal.** Lihat foto, putar video, dan unduh banyak file sekaligus tanpa kabel, akun, atau penyimpanan cloud. Cukup pasang Gapix di HP.

**Versi 3.0 beta** · Android 10 ke atas · ARM64, ARMv7, dan x86-64

> [!IMPORTANT]
> Gunakan Wi-Fi pribadi yang tepercaya. Gapix memakai HTTP tanpa enkripsi. PIN, foto, dan data sesi bisa terbaca oleh pihak yang dapat memantau lalu lintas jaringan. Hindari Wi-Fi publik dan jangan membuka akses dari internet.

## Mulai dalam lima langkah

1. **Pasang di HP.** Di halaman repositori GitHub, buka **Releases**, pilih rilis Gapix 3.0, lalu unduh `Gapix-3.0.apk` di bagian **Assets**. Buka APK untuk memasang. Jika Android meminta izin instalasi dari sumber tersebut, berikan hanya jika Anda memercayai sumbernya. Matikan kembali izin itu setelah selesai.
2. **Buka Gapix dan pilih izin media.** Beri akses penuh untuk menampilkan semua foto dan video lokal yang terindeks Android. Di Android 14 ke atas, Anda juga bisa memilih media tertentu.
3. **Hubungkan HP dan laptop ke Wi-Fi yang sama.** Di layar utama Gapix, ketuk **Bagikan → Mulai berbagi**. Biarkan **Izinkan kelola file** nonaktif untuk percobaan pertama.
4. **Buka alamat yang muncul di HP** melalui browser laptop. Jika tertulis `http://gapix.local`, ketik alamat itu. Jika ada angka setelah nama, sertakan juga angkanya. Anda bisa memindai QR dari perangkat lain.
5. **Masukkan PIN empat digit** dari HP. Galeri terbuka otomatis setelah digit terakhir. Untuk mengakhiri akses, ketuk **Aktif → Hentikan sesi** di HP.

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

## Verifikasi APK 3.0

Untuk memeriksa apakah berkas Anda sama dengan APK distribusi 3.0, bandingkan hasil SHA-256 dengan nilai di bawah ini. Nilai ini hanya berlaku untuk APK tersebut.

```text
625f0b18b64287b049ad17142f52d714e65959cc72023c9b8a1144a986ae0ec5
```

Di Windows, jalankan dari folder unduhan menggunakan PowerShell.

```powershell
Get-FileHash .\Gapix-3.0.apk -Algorithm SHA256
```

## Status pengujian dan laporan masalah

Lihat [catatan pengujian](TESTING.md) untuk cakupan pengujian dan batasan versi beta. Instalasi, izin media, dan koneksi Wi-Fi pada HP fisik masih perlu diverifikasi.

Saat melaporkan masalah di **Issues**, sertakan tipe HP, versi Android, browser, langkah untuk mengulang masalah, dan hasil yang diharapkan. Tutupi PIN, QR, alamat jaringan, nama file pribadi, dan foto sebelum mengunggah tangkapan layar.

<details>
<summary><strong>Untuk pengembang · Arsitektur dan build dari sumber</strong></summary>

Antarmuka Android memakai React Native dan Hermes. Java menghubungkan aplikasi ke MediaStore dan layanan Android. Rust dengan Axum dan Tokio menangani akses jaringan, PIN, dan izin sesi. Dashboard React dikemas dalam APK. JmDNS mengumumkan nama lokal selama sesi aktif.

Lingkungan build menggunakan Linux x86-64, JDK 21, Gradle 8.10.2, Android SDK 35, Build Tools 35.0.0, NDK r27c, Node.js 24, npm, dan Rust 1.85.1. Atur `JAVA_HOME`, `ANDROID_HOME`, `ANDROID_NDK_HOME`, dan `PATH`. Dari direktori utama proyek, jalankan perintah berikut.

```sh
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
bash build.sh
```

Hasilnya berada di `app/build/outputs/apk/release/app-release-unsigned.apk`. Tanda tangani APK dengan kunci Anda sendiri sebelum memasangnya. ID paket `id.localgallery.lan` dipertahankan untuk pembaruan LocalGallery. APK dengan sertifikat berbeda tidak dapat menimpa instalasi lama. Untuk instalasi berdampingan, ubah `applicationId` dan pertahankan namespace Java untuk JNI.

Jalankan `npm test` untuk uji komponen mobile. Setelah aset web dibuat, jalankan `python browser_test.py` dari direktori utama dengan Playwright dan Chromium terpasang.

</details>

## Lisensi dan atribusi

Belum ada lisensi umum untuk kode asli Gapix. Komponen pihak ketiga mengikuti lisensinya masing-masing. Lihat [kumpulan lisensi](licenses/), [Apache License 2.0](web/assets/LICENSE.txt), dan [pemberitahuan atribusi](web/assets/NOTICE.txt).

Gapix adalah proyek independen dan tidak berafiliasi dengan Google.
