# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 1 — Bootstrap Repository dan Project Setup** -> **DONE**
- **PHASE 2 — Database Schema, Model, Seeder, dan Relasi** -> **DONE**
- Siap berlanjut ke **PHASE 3 — Backend Authentication dan Role Authorization**

## Status Seluruh Fase

| Fase | Nama Fase | Status | Catatan |
|---|---|---|---|
| PHASE 0 | Discovery, Audit Repository, dan Technical Plan | `done` | Audit repo, tool, Laragon/MySQL, dan technical plan selesai |
| PHASE 1 | Bootstrap Repository dan Project Setup | `done` | Seluruh acceptance criteria & build debug APK Android lulus |
| PHASE 2 | Database Schema, Model, Seeder, dan Relasi | `done` | Schema MySQL, relasi Eloquent, seeder paket/setting/galeri, command admin aman, & test database lulus |
| PHASE 3 | Backend Authentication dan Role Authorization | `pending` | Berikutnya |
| PHASE 4 | Backend Public API: Settings, Packages, dan Gallery | `pending` | — |
| PHASE 5 | Backend Booking Engine | `pending` | — |
| PHASE 6 | Backend Admin API dan Business Rules | `pending` | — |
| PHASE 7 | Flutter Foundation dan Design System | `pending` | — |
| PHASE 8 | Flutter Customer Application | `pending` | — |
| PHASE 9 | Flutter Admin Application | `pending` | — |
| PHASE 10 | Integrasi End-to-End dan Quality Assurance | `pending` | — |
| PHASE 11 | Security, Performance, dan Production Readiness | `pending` | — |
| PHASE 12 | Deployment Backend | `pending` | — |
| PHASE 13 | Android Build, Signing, dan Release Candidate | `pending` | — |
| PHASE 14 | iOS Build dan App Store Preparation | `pending` | Terbatas pada Windows (butuh macOS/Xcode untuk build) |
| PHASE 15 | Final Review, Handover, dan Definition of Done | `pending` | — |

## Perubahan Utama

### PHASE 1 (Selesai)
- Root repository: [.gitignore](../.gitignore), [README.md](../README.md).
- Backend Laravel (`laravel/laravel v13.11.0`, `laravel/framework v13.49.0`): [.env.example](../backend/.env.example), `backend/.env` (ter-ignore Git), [config/app.php](../backend/config/app.php) (`Asia/Jakarta`), [bootstrap/app.php](../backend/bootstrap/app.php), [routes/api.php](../backend/routes/api.php) (`GET /api/v1/health`), [HealthCheckTest.php](../backend/tests/Feature/HealthCheckTest.php).
- Mobile Flutter (`wasana_mobile`, `android` & `ios`): [pubspec.yaml](../mobile/pubspec.yaml) (`flutter_riverpod`, `dio`, `go_router`, `flutter_secure_storage`, `intl`, `url_launcher`, `mocktail`), `lib/core`, `lib/app`, `lib/shared`, `lib/features`, [widget_test.dart](../mobile/test/widget_test.dart), `AndroidManifest.xml`, `Info.plist`.

### PHASE 2 (Selesai)
- **Enum & Helper:**
  - [UserRole.php](../backend/app/Enums/UserRole.php) (`admin`, `customer`).
  - [BookingStatus.php](../backend/app/Enums/BookingStatus.php) (`pending`, `contacted`, `negotiation`, `waiting_confirmation`, `confirmed`, `completed`, `cancelled`, aturan transisi & terminal status).
  - [PhoneNormalizer.php](../backend/app/Support/PhoneNormalizer.php) (normalisasi & validasi nomor WhatsApp `628...`).
- **Migrations:**
  - Pembaruan [create_users_table.php](../backend/database/migrations/0001_01_01_000000_create_users_table.php) (`phone` unique, `email` nullable unique, `role` indexed).
  - [create_packages_table.php](../backend/database/migrations/2026_12_29_000001_create_packages_table.php) (`price` integer Rupiah, `crew_count`, `is_active`, `softDeletes`).
  - [create_package_features_table.php](../backend/database/migrations/2026_12_29_000002_create_package_features_table.php) (`sort_order`, index `(package_id, sort_order)`).
  - [create_bookings_table.php](../backend/database/migrations/2026_12_29_000003_create_bookings_table.php) (`booking_code` unique, `idempotency_key`, snapshot paket & fasilitas JSON, `internal_note`, FK `RESTRICT ON DELETE`, index jadwal/status).
  - [create_booking_status_logs_table.php](../backend/database/migrations/2026_12_29_000004_create_booking_status_logs_table.php) (FK `booking_id` `RESTRICT ON DELETE`, `changed_by` `NULL ON DELETE`).
  - [create_galleries_table.php](../backend/database/migrations/2026_12_29_000005_create_galleries_table.php) & [create_app_settings_table.php](../backend/database/migrations/2026_12_29_000006_create_app_settings_table.php).
- **Models & Factories:**
  - [User.php](../backend/app/Models/User.php), [Package.php](../backend/app/Models/Package.php), [PackageFeature.php](../backend/app/Models/PackageFeature.php), [Booking.php](../backend/app/Models/Booking.php) (`buildPackageSnapshot`, relasi `package()->withTrashed()`), [BookingStatusLog.php](../backend/app/Models/BookingStatusLog.php), [Gallery.php](../backend/app/Models/Gallery.php), [AppSetting.php](../backend/app/Models/AppSetting.php).
  - Factories: `UserFactory`, `PackageFactory`, `PackageFeatureFactory`, `BookingFactory`, `GalleryFactory`.
- **Seeders & Command Admin Aman:**
  - [config/wasana.php](../backend/config/wasana.php), [PackageSeeder.php](../backend/database/seeders/PackageSeeder.php) (Paket Aruna, Maheswara, Paramita sesuai spesifikasi), [AppSettingSeeder.php](../backend/database/seeders/AppSettingSeeder.php), [GallerySeeder.php](../backend/database/seeders/GallerySeeder.php) (placeholder berlabel jelas), [AdminSeeder.php](../backend/database/seeders/AdminSeeder.php) (skip aman bila tanpa env password), [DatabaseSeeder.php](../backend/database/seeders/DatabaseSeeder.php).
  - [CreateAdminCommand.php](../backend/app/Console/Commands/CreateAdminCommand.php) (`php artisan wasana:create-admin`).
- **Tests & Dokumentasi:**
  - [PhoneNormalizerTest.php](../backend/tests/Unit/PhoneNormalizerTest.php) & [DatabaseSchemaTest.php](../backend/tests/Feature/DatabaseSchemaTest.php).
  - [database.md](database.md) berisi ERD, data dictionary, aturan integritas/snapshot, dan panduan seeder/command admin.

## Pengujian dan Hasil yang Dijalankan

### Verifikasi Akhir PHASE 1
| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `flutter doctor -v` | Lulus (Android & Web) | Flutter `3.50.4`, Dart `3.14.4`, Android toolchain SDK `36.0.0`, Java `25.0.4`, licenses accepted, Chrome |
| `flutter analyze --suppress-analytics` | Lulus | `No issues found!` (`83.7s`) |
| `flutter test --suppress-analytics` | Lulus | `1/1 All tests passed!` |
| `flutter build apk --debug --suppress-analytics` | Lulus | `assembleDebug` (`66.1s`), menghasilkan `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`169.434.342` bytes) |
| `adb devices -l` / `flutter devices` | Tidak ada device Android | Tidak ada perangkat fisik/emulator aktif terpasang saat verifikasi; emulator `Medium_Phone_API_37.0` tersedia |

### Verifikasi PHASE 2
| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `php artisan migrate:fresh --seed --force` (MySQL `wasana`) | Lulus | 9 migrasi & 4 seeder berjalan tanpa error; `AdminSeeder` skip aman tanpa env password |
| `php artisan db:seed --force` (uji idempotensi ke-2) | Lulus | Tidak ada duplikasi data pada `packages` (3), `package_features` (32), `app_settings` (7), `galleries` (3) |
| `./vendor/bin/pint --test` | Lulus | `passed` |
| `php artisan test` (SQLite `:memory:`) | Lulus | `12 passed, 68 assertions` |
| `php artisan test` (MySQL `wasana_test`) | Lulus | `12 passed, 68 assertions` (termasuk verifikasi FK MySQL `QueryException` & snapshot) |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):**
   - Environment Windows 11 tidak memiliki macOS/Xcode/CocoaPods; source code iOS tetap disiapkan, build/signing di macOS.
2. **Aset resmi & akun media sosial WASANA:**
   - Galeri menggunakan `[Placeholder]` dan `app_settings` untuk `instagram` / `tiktok` masih kosong sampai aset/handle resmi diberikan pemilik proyek.
3. **Pengujian langsung pada perangkat Android fisik/emulator:**
   - Tidak ada perangkat Android yang terpasang saat verifikasi PHASE 1 (`adb devices` kosong); APK debug berhasil dibuild dan siap diuji pada perangkat/emulator saat terhubung.

## Langkah Berikutnya

1. Melanjutkan **PHASE 3 — Backend Authentication dan Role Authorization**:
   - Instalasi & konfigurasi Laravel Sanctum.
   - Endpoint `/api/v1/register`, `/api/v1/login`, `/api/v1/logout`, `/api/v1/profile`, `/api/v1/profile/password`.
   - Middleware/policy role (`admin` & `customer`), rate limiting, dan feature tests otorisasi lengkap.
