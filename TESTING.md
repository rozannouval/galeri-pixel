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
