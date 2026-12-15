# Revisi UAS Scholarify — 14 Desember 2026

Struktur `backend/`, `flutter_app/`, `admin_php/`, dan `database/` tetap mengikuti repo. Framework yang digunakan oleh file proyek adalah Laravel 12, sesuai `composer.json`; API dan PHP native tetap terpisah.

| Permintaan | Hasil |
| --- | --- |
| Dua banner beranda | Banner lomba biru dan beasiswa teal, tersedia sebagai PNG. Admin dapat mengganti keduanya lewat Tampilan & QRIS. Aplikasi mengambil gambar dari API dan memiliki gambar cadangan lokal. |
| Poster katalog | Empat poster orisinal: Inovasi Muda, Ruang Visual, Beasiswa Cakrawala, Global Horizon. Tidak memakai logo lembaga sungguhan. |
| Lanjutkan pembayaran | Tombol membuka halaman QRIS, nominal, penerima, dan nomor tagihan. Konfirmasi mengubah status menjadi `paid` dan pengajuan menjadi `pending_review`. |
| QRIS sendiri | Admin mengunggah gambar QRIS dan mengatur nama penerima. QRIS asli tidak ada pada lampiran, sehingga perlu diunggah setelah instalasi. |
| Label pembayaran | `demo_paid` dan `demo_pending` lama dinormalisasi menjadi `paid` dan `pending`. Penjelasan teknis simulator dipindah ke dokumentasi. |
| Keamanan alur | Pemilik pengajuan saja yang bisa membayar; klik ulang tidak membuat tagihan atau riwayat ganda. Admin tidak bisa menyetujui pengajuan sebelum pembayaran. |
| Detail admin | Daftar ringkas berisi foto, judul, dan penerbit. Klik detail untuk informasi publik lengkap, pengunggah, pembayaran, peninjauan, dan penggantian poster. |
| Katalog rekaan | Dua lomba dan dua beasiswa publik, ditambah satu pengajuan menunggu pembayaran dan satu contoh penolakan di akun penyelenggara. Semuanya untuk presentasi. |
| Formulir pendaftaran | Formulir lokal bermerek Scholarify, validasi isian, dan halaman konfirmasi. Tidak bergantung pada tautan Google Forms palsu dan tidak mengirim data ke pihak lain. Admin dapat memilih formulir internal atau tautan eksternal. |
| Profil penyelenggara | Status Penyelenggara membuka nama organisasi, penanggung jawab, email, kontak, website, deskripsi, dan hasil verifikasi admin. |
| Penolakan | Alasan wajib disertakan. Riwayat tersimpan dan dapat dibuka pengguna. Pengajuan yang ditolak bisa diperbaiki dan diajukan ulang tanpa pembayaran kedua, dengan tingkat wilayah tetap sesuai tagihan awal. |
| Laporan pengguna | Lomba maupun beasiswa dapat dilaporkan melalui detail. Pengguna memilih alasan dan mengisi penjelasan. Laporan ganda yang masih aktif tidak diduplikasi. |
| Tindakan admin | Laporan bisa ditandai sedang ditinjau, dinyatakan tidak terbukti, atau diselesaikan dengan menyembunyikan informasi. Pengguna dapat melihat tanggapan di Laporan Saya. |
| Informasi tersembunyi | Tidak tersedia di katalog, endpoint detail, favorit, dan formulir. Halaman detail memeriksa ulang ketersediaan. |
| Sinkronisasi | Admin dan Flutter memakai API serta database yang sama. Katalog/favorit memeriksa ulang berkala; pengajuan dan detail juga memperbarui status. Tombol muat ulang tetap tersedia. |
| Media lintas port | Gambar dari PHP/Laravel mendukung CORS untuk Flutter web; unggahan tidak bergantung pada symlink Windows. |
| Database | Migration lengkap untuk database baru `scholarify_db2`, SQL dengan akun/dataset, dan setup otomatis tanpa reset database lama. |

## Lokasi gambar

- Banner: `backend/storage/app/public/branding/banner-lomba.png` dan `banner-beasiswa.png`.
- Poster: `backend/storage/app/public/posters/poster-*.png`.
- Cadangan banner Flutter: `flutter_app/assets/images/banner-*.png`.
- Media dilayani lewat `/media/...`; poster baru disimpan otomatis setelah admin mengunggahnya.

## Batas penggunaan

Seluruh program dan organisasi bawaan adalah rekaan. Simulator pembayaran tidak memiliki koneksi ke bank atau gateway dan tidak dapat memverifikasi transfer nyata. Tombol Sudah Membayar menjalankan konfirmasi simulator. Formulir pendaftaran lokal hanya memvalidasi masukan dan menampilkan nomor konfirmasi; bukan Google Forms atau pendaftaran ke lembaga sungguhan. Tidak ada pengiriman email/WhatsApp otomatis. Gunakan hanya untuk presentasi yang dimaksud.

## Kompatibilitas

PHP minimal 8.2, Flutter minimal 3.35 / Dart 3.9. Disarankan menggunakan Flutter yang sudah berhasil menjalankan proyek di laptop. Jika dependency meminta SDK lebih baru, jalankan `flutter pub get` dengan SDK stabil yang sesuai. Paket tidak menyertakan SDK Flutter, cache build, konfigurasi path SDK laptop, atau riwayat `.git`.
