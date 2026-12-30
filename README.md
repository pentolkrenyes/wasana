# WASANA Mobile

Aplikasi mobile resmi **WASANA Wedding Organizer** untuk membantu calon pengantin mengenal layanan, memilih paket pernikahan, dan mengajukan pemesanan, sekaligus membantu admin mengelola booking, paket, dan data klien.

> *"Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami."*

---

## Ringkasan Fitur MVP

### Calon Pengantin (`customer`)
- Melihat profil usaha, paket layanan (`Aruna`, `Maheswara`, `Paramita`), dan galeri WASANA.
- Registrasi akun dan login aman berbasis token Sanctum (`FlutterSecureStorage`).
- Membuat booking acara dengan pencegahan duplikasi (`Idempotency-Key` UUID v4), snapshot paket/harga, dan kode booking unik `WSN-...`.
- Memantau daftar dan timeline riwayat status booking milik sendiri serta mengelola profil/password.
- Menghubungi admin WASANA melalui tombol WhatsApp manual (`0858 6975 7356`).

### Admin (`admin`)
- Melihat ringkasan dashboard real-time (11 statistik agregasi MySQL).
- Mengelola, mencari, memfilter, dan memperbarui status booking dengan pencatatan log status dan proteksi konflik tanggal (`HTTP 409`).
- Mengelola paket layanan, urutan fasilitas, arsip aman, serta unggah gambar paket (`JPEG`/`PNG`/`WebP`, maks `5 MB`).
- Melihat daftar dan riwayat booking klien (read-only) serta mengelola profil admin.

---

## Teknologi

- **Mobile:** Flutter (`3.50.4`), Dart (`3.14.4`), Material 3, Riverpod (`3.5.0`), GoRouter (`18.2.1`), Dio (`5.12.0`), Flutter Secure Storage (`11.2.0`), `package_info_plus` (`10.2.2`), `image_picker`, `url_launcher`, `intl`
- **Backend:** Laravel (`v13.49.0`), PHP (`8.3`), Laravel Sanctum (`v4.5.0`)
- **Database:** MySQL / MariaDB (`8.0.30` lokal)
- **Production API:** `https://api.wasana.web.id/api/v1` (AnymHost Laravel Hosting)
- **Zona Waktu Bisnis:** `Asia/Jakarta`

---

## Struktur Repository

```text
wasana app/
├── AGENTS.md           # Panduan utama arsitektur, aturan bisnis, & fase MVP
├── README.md           # Ringkasan & panduan cepat
├── .gitignore          # Aturan ignore .env, keystore, APK/AAB/IPA, & backup SQL
├── docs/               # Dokumentasi lengkap, QA, build, handover, & Direct APK
├── distribution/       # Paket website statis unduh Direct APK (wasana.web.id/download)
├── scripts/            # Skrip verifikasi & staging rilis Direct APK
├── backend/            # Laravel 13 REST API (/api/v1)
└── mobile/             # Flutter Mobile Application (Android & iOS)
```

---

## Setup Ringkas

### Backend (Lokal)
```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan storage:link
php artisan migrate
php artisan db:seed
php artisan wasana:create-admin
php artisan serve --host=0.0.0.0 --port=8000
```

### Mobile (Flutter)
```bash
cd mobile
flutter pub get

# Jalankan di Android Emulator / perangkat (default terhubung ke https://api.wasana.web.id)
flutter run

# Override opsional ke backend Laravel lokal (Android Emulator)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Build Android Release menuju production API (Direct APK)
flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id

# Verifikasi signing & staging wasana-<version>.apk + version.json (dari root repo)
powershell -ExecutionPolicy Bypass -File ".\scripts\prepare-direct-apk-release.ps1" -SyncWebsiteManifest
```

---

## Menjalankan Pemeriksaan & Test

### Backend
```bash
cd backend
php vendor/bin/pint --test
php artisan route:list --path=api
php artisan test
```

### Mobile
```bash
cd mobile
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --no-pub
flutter test --no-pub
```

---

## Dokumentasi Lengkap

- **Panduan Utama & Serah Terima:** [AGENTS.md](AGENTS.md) · [docs/handover.md](docs/handover.md) · [docs/progress.md](docs/progress.md) · [docs/distribution-roadmap.md](docs/distribution-roadmap.md) · [docs/direct-apk-distribution.md](docs/direct-apk-distribution.md)
- **Arsitektur, Database, & API:** [docs/architecture.md](docs/architecture.md) · [docs/database.md](docs/database.md) · [docs/api.md](docs/api.md) · [docs/authentication.md](docs/authentication.md) · [docs/booking-workflow.md](docs/booking-workflow.md)
- **Pengembangan & Pengujian:** [docs/environment-audit.md](docs/environment-audit.md) · [docs/development.md](docs/development.md) · [docs/testing.md](docs/testing.md) · [docs/security.md](docs/security.md) · [docs/security-review.md](docs/security-review.md) · [docs/performance-review.md](docs/performance-review.md)
- **Deployment & Build:** [docs/deployment.md](docs/deployment.md) · [docs/anymhost-setup.md](docs/anymhost-setup.md) · [docs/anymhost-deployment.md](docs/anymhost-deployment.md) · [docs/build-android.md](docs/build-android.md) · [docs/build-ios.md](docs/build-ios.md) · [docs/branding-and-splash.md](docs/branding-and-splash.md)
- **Detail Arsitektur Mobile:** [docs/mobile-architecture.md](docs/mobile-architecture.md) · [docs/mobile-design-system.md](docs/mobile-design-system.md) · [docs/mobile-navigation.md](docs/mobile-navigation.md) · [docs/mobile-customer.md](docs/mobile-customer.md) · [docs/mobile-admin.md](docs/mobile-admin.md)
