# Scholarify Flutter

Aplikasi pelanggan dan penyelenggara. Gunakan API Laravel pada folder `../backend`.

```sh
flutter pub get
flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

Android emulator:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

Minimal Flutter 3.35 / Dart 3.9. Untuk HP fisik, gunakan IP LAN laptop, jalankan backend pada host 0.0.0.0, dan hubungkan HP ke jaringan yang sama.

Uji dan build:

```sh
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

QRIS, kedua banner, dan poster program dikelola oleh admin. Mulai dari petunjuk `../MULAI_DI_SINI.txt`.
