# Scholarify Laravel API

Laravel 12, Sanctum, dan MySQL. Struktur dan versi framework mengikuti proyek awal.

1. Salin `.env.example` menjadi `.env`; isi akun MySQL dan gunakan `DB_DATABASE=scholarify_db2`.
2. Jalankan `php tools/SETUP_DB2.php` untuk membuat database, migration, dan data presentasi.
3. Jalankan `php -d upload_max_filesize=8M -d post_max_size=24M -S 127.0.0.1:8000 -t public`.
4. Periksa `/api/health`. Admin PHP berada di `../admin_php` pada port 8081.

Media tersedia di `/media/posters/...` dan `/media/branding/...`. Route media memiliki CORS untuk Flutter web, sehingga tidak memerlukan storage symlink pada Windows.

`php artisan test` menjalankan pengujian dengan database SQLite memory. Untuk test MySQL gunakan database pengujian terpisah dan konfigurasi DB yang sesuai, bukan database yang sedang dipakai presentasi.

Dataset presentasi hanya untuk `APP_ENV=local/testing`. Simulator `SCHOLARIFY_PAYMENT_MODE=demo` tidak memakai payment gateway. Selengkapnya ada di README utama dan MULAI_DI_SINI.txt.
