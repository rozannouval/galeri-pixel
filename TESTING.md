# Pemeriksaan Gapix 3.9.0

Tes Flutter mencakup perpindahan tab saat Liquid Glass aktif, penyimpanan status ajakan GitHub, judul tab, geometri kolase untuk 2–9 foto, pembatasan durasi musik dan pengiriman teks bersama mask serta markup.

Sebelum rilis, periksa di perangkat Android:

- Pasang baru dan buka slide kedua. Coba tolak, beri izin terbatas, lalu beri akses penuh. Pastikan dialog izin muncul pada permintaan pertama dan izin notifikasi tidak ikut diminta.
- Pilih dua foto dan satu video. Periksa posisi Sampah di kanan dan buramkan foto. Buka ulang aplikasi, periksa sampul album dan geser antarhalaman. Pastikan foto tetap buram tanpa kilatan gambar asli dan video tetap bisa diputar.
- Buka satu foto, ketuk Perjelas lalu kembali ke galeri. Pastikan foto kedua masih buram dan file asli tidak berubah.
- Coba slider video dalam posisi tegak, mendatar dan layar penuh. Periksa indikator waktu, volume, kecepatan, tangkap frame dan tombol maju/mundur.
- Buka Pengaturan dan akses Kebijakan Privasi, Bagikan aplikasi serta GitHub tanpa submenu Tentang.

- Geser dan ketuk beberapa tab saat latar foto bergulir. Periksa ujung bilah saat transisi, tema terang dan gelap, serta Share Live.
- Buat kolase, tukar posisi, ubah bingkai dan periksa JPEG. Simpan teks pada foto yang dipangkas dan diputar.
- Gunakan klip vertikal dan horizontal dengan dan tanpa suara. Pangkas detik 1–9, hapus detik 3–5, pilih musik detik 4–10. Hasil sekitar 6 detik. Periksa warna, orientasi, sinkronisasi, dan volume 0%, 100% serta 1000% pada volume pemutaran rendah.
- Hubungkan browser melalui PIN. Periksa ketiga gaya, pencarian, pilih semua, unduh dan tampilan sempit. Tes otomatis browser memerlukan Playwright dan Chromium.

# Pemeriksaan Gapix 3.5.0

- Analisis Dart dan tujuh tes Flutter lulus. Tes mencakup preferensi label dan tema, perpindahan tab, gestur detail, serta data dua mask bersama rotasi dan markup.
- Editor Java dikompilasi dengan Android SDK 36. Bundle dashboard lolos pemeriksaan sintaks Node.
- Pengujian perangkat masih diperlukan. Periksa foto dengan beberapa mask yang tumpang tindih, simpan lalu bandingkan dengan pratinjau. Uji video vertikal dan horizontal dengan dan tanpa suara, periksa titik awal keyframe, sinkronisasi audio, orientasi, serta berkas asli.

# Pemeriksaan Gapix 3.0

## Diuji dalam pengembangan

- React Native dengan data simulasi. Tahan item, pilih semua, batalkan semua, pilih dan batalkan satu tanggal, buka album dan panel berbagi.
- Chromium dengan 10.000 entri simulasi. Pencarian, pergantian album, pratinjau, navigasi, pilihan tanggal, pilih semua dan batalkan dengan klik atau Ctrl+A, serta penggeser sampai item terakhir.
- Server Rust di Linux dan adapter Java dengan penyimpanan simulasi. Login, HTTP Range, unduh asli dan ZIP, pembatasan tulis, unggah, salin, blokir permintaan asal asing, penolakan perubahan tanpa persetujuan dan jeda setelah lima PIN salah.
- Chromium melalui Rust dan Java dengan berkas uji. Login otomatis, thumbnail dan ZIP dalam mode baca dan mode kelola.

## Belum diverifikasi pada HP

- Instalasi bersih dan pembaruan dari versi 2.0.
- Tampilan fisik, animasi, izin sebagian dan akses penuh pada versi Android berbeda.
- Penemuan gapix.local, port 80, transfer lewat Wi-Fi dan operasi MediaStore di perangkat nyata.

## Uji singkat yang disarankan

Gunakan jaringan pribadi dan beberapa media percobaan. Periksa alamat utama, alamat alternatif, penolakan PIN salah, pembatalan seleksi, serta apakah sesi benar-benar berhenti. Untuk mode kelola, verifikasi salinan dan unduhan sebelum memindahkan atau menghapus file.
