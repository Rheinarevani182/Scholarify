# Scholarify — Struktur langsung di root

Buka folder `Scholarify` di VS Code. Di tingkat pertama terlihat **`backend/`, `flutter_app/`, `admin_php/`**; tidak ada pembungkus SOURCE. Untuk pemasangan, lihat `MULAI_DI_SINI.txt`.

## Komponen

- **backend**: Laravel REST API, Sanctum authentication, profil organizer, publikasi kompetisi dan beasiswa, HTM peserta terpisah dari biaya publikasi, favorit, status pengajuan, laporan, admin, pembayaran simulasi, migration aditif.
- **flutter_app**: katalog, filter/pencarian, detail, login/daftar, profil, pengajuan, favorit, publikasi dan poster.
- **admin_php**: dashboard admin PHP Native; sumber dan moderasi lomba/beasiswa, organizer, pembayaran uji.

## Integrasi lokal

Backend Laravel yang telah dipasang di `C:\laragon\www\Scholarify_2\backend` merupakan sumber framework/.env/vendor. `01_SIAPKAN_SCHOLARIFY.bat` menyalin hanya file framework yang kurang ke `Scholarify/backend` dan **mempertahankan seluruh source Scholarify dalam paket ini**. Script melakukan backup SQL sebelum opsi migration dan tidak melakukan reset database.

> **Catatan kejujuran:** folder backend dalam ZIP merupakan source aplikasi Laravel dan migrasi, bukan salinan seluruh `vendor/` maupun `artisan`. File tersebut dilengkapi dari instalasi Laravel yang saat ini sudah berfungsi, tanpa perlu membuat Laravel baru.

## QA

Pemeriksaan statis terdapat dalam `HASIL_QA_SEBELUM_DIPASANG.md`. Belum ada pengujian langsung pada PC pengguna untuk semua workflow.
