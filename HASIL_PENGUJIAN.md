# Hasil Pengujian Scholarify UAS

Tanggal: 14 Desember 2026. Baseline GitHub: `10a2dad45553eb91df5a950a3673a0bba9fac157`. Pemeriksaan dilakukan pada salinan proyek terpisah; repository GitHub tidak ditimpa.

| Pemeriksaan | Hasil |
| --- | --- |
| PHP lint source aplikasi, admin, routes, migration, seeder | Lolos |
| Backend PHPUnit pada SQLite memory | 20 tes, 102 assertion, lolos |
| Backend PHPUnit pada MariaDB 11.8.9 melalui koneksi MySQL | 20 tes, 102 assertion, lolos |
| Setup database baru lewat `tools/SETUP_DB2.php` | Berhasil membuat dan mengisi scholarify_db2 |
| SQL siap impor | Ekspor scholarify_db2.sql berhasil diimpor ke database verifikasi terpisah; semua migration tercatat |
| Upgrade skema lama dari SQL lampiran | Migration tambahan dan seeder berhasil tanpa menghapus tabel lama |
| Dart analyzer pada lib dan test | No issues found |
| Flutter widget test | 5 tes, lolos |
| Flutter build web release | Berhasil, termasuk Wasm dry run; sumber CanvasKit lokal |
| Browser admin desktop | Login, dashboard, daftar ringkas, buka detail, unggah gambar, formulir pendaftaran lokal, laporan dan sembunyikan/tampilkan kembali berhasil |
| Browser admin mobile 390 px | Dashboard, lomba, beasiswa, laporan, dan pengaturan muat tanpa overflow halaman |
| Flutter web di browser | Katalog dan gambar dari API tampil; login, profil penyelenggara, pengajuan, halaman QRIS, dan konfirmasi pembayaran simulator sampai kembali ke pengajuan berhasil |
| CORS media | Respons gambar memiliki Access-Control-Allow-Origin; poster/banner dapat dibaca Flutter web lintas port |

## Cakupan backend

- Akses publik, poster, dan tautan formulir internal.
- Registrasi tidak dapat menaikkan hak akses menjadi admin.
- Pengguna biasa tidak dapat memanggil endpoint admin atau mengunggah pengajuan.
- Pengajuan identitas penyelenggara dan persetujuan admin.
- Harga publikasi ditentukan server, status tidak bisa dipalsukan dari klien.
- Checkout berulang memakai tagihan yang sama; konfirmasi berulang tidak menduplikasi pembayaran/riwayat.
- Pembayaran hanya dapat dikonfirmasi pemilik pengajuan dan hanya pada mode simulator.
- Admin tidak dapat menyetujui pengajuan yang belum dibayar.
- Penolakan wajib beralasan; alasan lama tetap ada setelah perbaikan; tidak dikenai tagihan kedua.
- Laporan lomba dan beasiswa diteruskan kepada admin, termasuk judul informasi.
- Informasi tersembunyi tidak tersedia pada katalog, detail, favorit, atau formulir.
- Laporan aktif tidak digandakan oleh klik ulang dan riwayat laporan hanya terlihat oleh pelapornya.
- Pengunggahan banner/QRIS/poster, penyajian media, dan CORS.
- Formulir lokal memvalidasi isian dan menampilkan konfirmasi.
- Status pembayaran versi lama dinormalisasi, statistik admin sesuai dataset.

## Cakupan Flutter widget test

Halaman tagihan dan kondisi QRIS belum diatur, tagihan yang sudah lunas, penolakan/riwayat pengajuan, profil penyelenggara terverifikasi, dan validasi laporan yang terlalu singkat.

## Batas pemeriksaan

Lingkungan uji menggunakan Linux, PHP 8.4.27, MariaDB 11.8.9, Flutter 3.50.3, Dart 3.14.3, dan Chromium headless. Windows Laragon, MySQL 8.4.3 asli, emulator Android, perangkat fisik, dan build APK belum dijalankan di sini. File BAT/PowerShell disiapkan untuk Windows; akun serta port MySQL laptop tetap perlu disesuaikan.

QRIS asli pengguna tidak ada di lampiran. Uji unggah memakai berkas gambar pengujian terpisah yang tidak dimasukkan sebagai QRIS bawaan ZIP. Pengujian pembayaran tidak melibatkan scan/transfer nyata. Formulir lokal tidak mengirim data ke lembaga luar. Hasil ini membuktikan alur yang diuji, bukan jaminan bahwa setiap konfigurasi laptop akan identik.
