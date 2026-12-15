# Scholarify

Platform lomba dan beasiswa untuk UAS: Flutter, Laravel 12 REST API + MySQL, dan web admin PHP native. Struktur utama mengikuti repository `Rheinarevani182/Scholarify`, baseline commit `10a2dad45553eb91df5a950a3673a0bba9fac157`.

Baca **MULAI_DI_SINI.txt** untuk pemasangan pada database baru **scholarify_db2**. Source, dependency backend, dua banner, empat poster, migration, dataset, dan SQL siap impor disertakan.

## Jalankan lokal

1. Nyalakan MySQL Laragon dan sesuaikan `backend/.env` dari `.env.example`.
2. `01_SIAPKAN_SCHOLARIFY.bat` membuat database baru dan mempersiapkan dataset.
3. `03_SIAPKAN_FLUTTER.bat`, lalu `02_JALANKAN_SCHOLARIFY.bat`.
4. Admin di `http://127.0.0.1:8081/login.php`; Flutter web di `http://localhost:5173`.

Admin `admin@scholarify.test`, penyelenggara `penyelenggara@scholarify.test`, pengguna `pengguna@scholarify.test`. Password: `Scholarify2026!`.

Unggah QRIS milik sendiri di **Tampilan & QRIS**. QRIS asli tidak disertakan karena tidak ada pada lampiran. Di menu yang sama, admin dapat mengganti kedua banner beranda. Poster program dapat diganti dari detail program.

## Perilaku

Pengajuan → pembayaran QRIS → `paid` → peninjauan admin → terbit atau ditolak. Penolakan memiliki alasan dan riwayat; perbaikan dapat diajukan ulang tanpa tagihan kedua. Pengguna dapat melaporkan lomba/beasiswa. Admin dapat meninjau, menolak laporan yang tidak terbukti, atau menyembunyikan informasi. Informasi tersembunyi tidak tersedia di katalog, detail, favorit, maupun formulir pendaftaran.

Dataset bawaan dan seluruh organisasi adalah rekaan untuk presentasi. Formulir lokal meniru alur pendaftaran, memvalidasi masukan, dan menampilkan konfirmasi tanpa mengirim ke lembaga luar atau menyimpan data peserta sebagai pendaftaran nyata. Tidak dibuat tautan Google Forms palsu. Admin dapat mengganti dengan tautan eksternal jika diperlukan.

`SCHOLARIFY_PAYMENT_MODE=demo` mengaktifkan simulator internal tanpa payment gateway. Tombol **Sudah Membayar** mengubah status di database; tidak memantau transfer nyata. Catatan teknis ini disimpan di dokumentasi, tidak ditampilkan pada interface presentasi. Jangan mentransfer uang pada saat uji.

## Pemeriksaan

Backend: `cd backend && php artisan test`. Flutter: `cd flutter_app && flutter analyze && flutter test && flutter build web --release --dart-define=API_BASE_URL=http://127.0.0.1:8000/api`.

Lihat **HASIL_PENGUJIAN.md** untuk pemeriksaan yang benar-benar telah dijalankan beserta batasnya.
