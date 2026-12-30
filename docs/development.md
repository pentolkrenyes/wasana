# Development & Technical Plan — WASANA Mobile

Dokumen ini merangkum konfigurasi teknologi aktual, versi dependency terinstal, panduan setup lokal, serta technical plan lintas fase (**PHASE 0 – PHASE 15**) sesuai `AGENTS.md`.

---

## 1. Versi Tool & Framework Aktual

| Tool / Komponen | Versi Terverifikasi | Lokasi / Catatan |
|---|---|---|
| OS Development | Windows 11 | Target build: Android (lokal), iOS (siapkan source; build di macOS) |
| Git | `2.37.3.windows.1` | — |
| PHP | `8.3.30` (CLI, ZTS VC 2019 x64) | `C:\laragon\bin\php\php\php.exe` |
| Composer | `2.9.7` | — |
| MySQL (Laragon) | `8.0.30` | `127.0.0.1:3306`, database `wasana` & `wasana_test` (`utf8mb4_unicode_ci`) |
| Laravel Skeleton / Framework | `laravel/laravel v13.11.0` / `laravel/framework v13.49.0` | `backend/` |
| PHPUnit / Pint | `phpunit/phpunit 12.5.51` / `laravel/pint v1.33.0` | `backend/vendor/bin/` |
| Node.js / npm | Tersedia via Laragon | `C:\laragon\bin\nodejs\` |
| Flutter | `3.50.4` | — |
| Dart | `3.14.4` | — |
| Android SDK | `cmdline-tools 24.0.0`, `build-tools 36.0.0`, `platform-tools 37.0.3`, `platforms/android-37.0` | Licenses accepted, Android Studio JDK tersedia; lihat catatan NDK & Platform 36 di Bagian 5 |
| Chrome | `159.0.8154.113` | Browser tersedia |

---

## 2. Dependency Terinstal (PHASE 1)

### 2.1 Backend (`backend/composer.json` & `composer.lock`)
- **Runtime:** `php: ^8.3`, `laravel/framework: ^13.17` (`v13.49.0`), `laravel/tinker: ^3.0` (`v3.2.0`)
- **Dev & Quality:** `fakerphp/faker: ^1.23` (`v1.24.1`), `laravel/pail: ^1.2.5` (`v1.3.0`), `laravel/pao: ^1.0.6` (`v1.1.7`), `laravel/pint: ^1.27` (`v1.33.0`), `mockery/mockery: ^1.6` (`1.6.15`), `nunomaduro/collision: ^8.6` (`v8.10.0`), `phpunit/phpunit: ^12.5.12` (`12.5.51`)
- **Catatan Composer Windows:** `optimize-autoloader` di `backend/composer.json` disetel `false` agar `composer dump-autoload` saat development tidak memindai ribuan file secara lambat; saat build production gunakan `composer install --no-dev --optimize-autoloader`.
- **Fase berikutnya:** `laravel/sanctum` akan dipasang pada PHASE 3.

### 2.2 Mobile (`mobile/pubspec.yaml` & `pubspec.lock`)
- **Runtime:**
  - `flutter_riverpod: ^3.5.0`
  - `dio: ^5.12.0`
  - `go_router: ^18.2.1`
  - `flutter_secure_storage: ^11.2.0`
  - `intl: ^0.20.3`
  - `url_launcher: ^6.3.3`
  - `image_picker: ^1.2.4` (beserta permission `NSPhotoLibraryUsageDescription` di `ios/Runner/Info.plist` pada PHASE 9)
  - `material_ui: ^1.1.0` (`1.14.0` terpasang dari template Flutter 3.50.4)
  - `cupertino_icons: ^1.0.8` (`1.0.9`)
- **Dev & Testing:**
  - `integration_test` (Flutter SDK)
  - `flutter_lints: ^6.0.0`
  - `mocktail: ^1.0.5`

---

## 3. Struktur Repository Saat Ini

```text
wasana app/
├── AGENTS.md
├── README.md
├── .gitignore
├── docs/
│   ├── environment-audit.md
│   ├── development.md
│   └── progress.md
├── backend/
│   ├── .env                 (di-ignore Git, konfigurasi lokal MySQL Laragon)
│   ├── .env.example         (template tanpa credential)
│   ├── app/
│   │   ├── Http/Controllers/Api/V1/
│   │   ├── Http/Requests/
│   │   ├── Http/Resources/
│   │   ├── Models/
│   │   ├── Policies/
│   │   └── Services/
│   ├── bootstrap/app.php    (wiring routes/api.php & JSON error handler)
│   ├── config/app.php       (APP_TIMEZONE default Asia/Jakarta)
│   ├── routes/api.php       (GET /api/v1/health)
│   └── tests/Feature/HealthCheckTest.php
└── mobile/
    ├── assets/{images,icons,fonts}/
    ├── lib/
    │   ├── main.dart
    │   ├── app/app.dart
    │   ├── core/{config,constants,errors,network,router,storage,theme,utils}/
    │   ├── shared/{models,widgets}/
    │   └── features/{auth,home,packages,booking,gallery,profile,admin}/
    └── test/widget_test.dart
```

---

## 4. Setup Lokal & Konfigurasi Environment

### 4.1 Backend Laravel (`backend/`)
1. Nyalakan Laragon -> **Start All** (MySQL `8.0.30` pada `127.0.0.1:3306`).
2. Pastikan database `wasana` dan `wasana_test` tersedia:
   ```sql
   CREATE DATABASE IF NOT EXISTS wasana CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   CREATE DATABASE IF NOT EXISTS wasana_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
3. Salin `backend/.env.example` ke `backend/.env`, isi `DB_USERNAME=root` (dan password jika ada), lalu jalankan:
   ```bash
   cd backend
   composer install
   php artisan key:generate
   php artisan storage:link
   php artisan serve --host=0.0.0.0 --port=8000
   ```
4. Uji endpoint health: `GET http://127.0.0.1:8000/api/v1/health`.

### 4.2 Mobile Flutter (`mobile/`)
Panduan arsitektur, design system, customer app, booking, dan navigasi mobile tersedia lengkap di:
- [mobile-architecture.md](mobile-architecture.md)
- [mobile-design-system.md](mobile-design-system.md)
- [mobile-navigation.md](mobile-navigation.md)
- [mobile-customer.md](mobile-customer.md)
- [mobile-authentication.md](mobile-authentication.md)
- [mobile-booking.md](mobile-booking.md)
- [mobile-admin.md](mobile-admin.md)
- [mobile-admin-bookings.md](mobile-admin-bookings.md)
- [mobile-admin-packages.md](mobile-admin-packages.md)
- [mobile-admin-clients.md](mobile-admin-clients.md)
- [testing.md](testing.md)

Konfigurasi API base URL tersedia di `lib/core/config/app_config.dart` melalui `--dart-define`:

| Target | Perintah / Base URL |
|---|---|
| Default (`flutter run` tanpa `--dart-define`) | `https://api.wasana.web.id/api/v1` |
| Android Emulator (override backend lokal) | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000` |
| iOS Simulator / Desktop (override backend lokal) | `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000` |
| Perangkat fisik di LAN lokal | `flutter run --dart-define=API_BASE_URL=http://<IP-LAN-PC>:8000/api/v1` |
| Production / Release (`https://` wajib) | `flutter build ... --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id` |

Perintah harian pengembangan Flutter dari direktori `mobile/`:
- **Jalankan aplikasi (terhubung ke API production `https://api.wasana.web.id`):** `flutter run` (atau tambahkan `--dart-define=API_BASE_URL=...` bila menguji backend lokal)
- **Format & static analysis:** `dart format .` dan `flutter analyze`
- **Jalankan unit & widget tests:** `flutter test`
- **Buat APK debug Android:** `flutter build apk --debug` (output di `mobile/build/app/outputs/flutter-apk/app-debug.apk`)

---

## 5. Catatan Build Android & Troubleshooting

- Build debug APK (`flutter build apk --debug`) telah diverifikasi berhasil setelah pemasangan komponen Android SDK yang dibutuhkan (`compileSdkVersion = 36`, `ndkVersion = "28.2.13676358"`), menghasilkan output `mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- Build `debug` dan `profile` mengizinkan cleartext HTTP khusus pengembangan lokal melalui `mobile/android/app/src/{debug,profile}/AndroidManifest.xml`, sedangkan `main/AndroidManifest.xml` (`release`) tetap menegakkan default HTTPS.
- Jika pada mesin developer lain muncul error `Android sdkmanager did not install NDK 28.2.13676358` akibat `cmdline-tools 24.0.0` memecah tanda `;` pada `sdkmanager.bat`, pasang komponen secara langsung melalui `android.exe` (menggunakan `/` bukan `;`) atau Android Studio SDK Manager:
  ```powershell
  & "$env:LOCALAPPDATA\Android\sdk\cmdline-tools\latest\bin\android.exe" --sdk="$env:LOCALAPPDATA\Android\sdk" sdk install ndk/28.2.13676358 cmake/3.22.1 platforms/android-36
  ```

---

## 6. Technical Plan Lintas Fase (PHASE 2 – PHASE 15)

1. **PHASE 2:** Migration & model (`users`, `packages`, `package_features`, `bookings`, `booking_status_logs`, `galleries`, `app_settings`), seeder paket Aruna/Maheswara/Paramita, command/seeder admin aman via env, `docs/database.md`.
2. **PHASE 3:** Laravel Sanctum, register customer, login identifier, logout/revoke, profile & password update, role guard, rate limit, `docs/api.md`.
3. **PHASE 4:** Public API (`settings`, `packages`, `gallery`).
4. **PHASE 5:** Booking Engine (kode `WSN-YYYYMMDD-XXXXXX`, snapshot harga/fasilitas, validasi tanggal `Asia/Jakarta` & normalisasi WA, header `Idempotency-Key`, isolasi akun `404`, penguncian double booking 3 lapis; lihat [booking-workflow.md](booking-workflow.md)).
5. **PHASE 6:** Admin API & Business Rules (dashboard statistik real-time `Asia/Jakarta`, CRUD paket + validasi upload gambar 5MB + arsip aman, manajemen klien read-only tanpa field sensitif).
6. **PHASE 7:** Flutter Foundation & Design System (theme dual-role Customer/Admin, design tokens, 16 reusable widgets, Dio + Auth/Logging interceptors + `ApiErrorMapper`, Secure Storage, GoRouter role guard, formatter Rupiah & tanggal `Asia/Jakarta`, DTO selaras backend).
7. **PHASE 8:** Customer App (Login, Register, Session restore `/profile`, Home API, Package List & Detail, Gallery filter/pagination/lightbox, Booking Form + Summary + UUID Idempotency + `409`, Booking Saya + Detail Timeline, Profile/Edit/Change Password, WhatsApp `url_launcher`).
8. **PHASE 9:** Admin App (Dashboard, Booking search/filter/status + 409 conflict, Package CRUD/upload/archive, Client management, Profil Admin).
9. **PHASE 10–15:** E2E Skenario A–E, QA, Security/Performance review, Deployment Laravel + MySQL ke **AnymHost Laravel Hosting** (`https://api.wasana.web.id`, cPanel/SSH/Git/Composer/LiteSpeed — lihat [anymhost-setup.md](anymhost-setup.md) & [anymhost-deployment.md](anymhost-deployment.md)), Android APK/AAB signing, iOS prep (macOS), Final Handover.
