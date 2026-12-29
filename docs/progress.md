# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 12 — Deployment Backend Laravel ke AnymHost (`https://api.wasana.web.id`)** -> **IN PROGRESS (STAGE A — Preflight Audit Selesai)**
- Target deployment: **AnymHost Laravel Hosting (Paket Competent, cPanel, MySQL, LiteSpeed Enterprise)** — rencana Supabase/Render dibatalkan.
- Belum ada file yang diunggah ke server produksi; menunggu sesi verifikasi SSH/cPanel untuk **Stage B**.

## Status Seluruh Fase

| Fase | Nama Fase | Status | Catatan |
|---|---|---|---|
| PHASE 0 | Discovery, Audit Repository, dan Technical Plan | `done` | Audit repo, tool, Laragon/MySQL, dan technical plan selesai |
| PHASE 1 | Bootstrap Repository dan Project Setup | `done` | Seluruh acceptance criteria & build debug APK Android lulus |
| PHASE 2 | Database Schema, Model, Seeder, dan Relasi | `done` | Schema MySQL, relasi Eloquent, seeder, command admin aman, & test database lulus (checkpoint `758a3c9`) |
| PHASE 3 | Backend Authentication dan Role Authorization | `done` | Laravel Sanctum (`v4.5.0`), register/login/logout/profile/password, role middleware, rate limiting (checkpoint `69afd88`, tag `phase-3-complete`) |
| PHASE 4 | Backend Public API: Settings, Packages, dan Gallery | `done` | Endpoint publik `settings`, `packages`, `packages/{id}`, `gallery`, anti-N+1 (checkpoint `a26bf3d`, tag `phase-4-complete`) |
| PHASE 5 | Backend Booking Engine | `done` | Booking customer, snapshot, `WSN`, idempotency SHA-256, status & 3-layer date locking (checkpoint `952d446`, tag `phase-5-complete`) |
| PHASE 6 | Backend Admin API dan Business Rules | `done` | Dashboard agregasi DB, CRUD & arsip paket + upload gambar 5MB, manajemen klien read-only (checkpoint `366f01f`, tag `phase-6-complete`) |
| PHASE 7 | Flutter Foundation dan Design System | `done` | Design tokens, dual theme Customer/Admin, 16 reusable widgets, Splash, GoRouter + guard (checkpoint `ea27885`, tag `phase-7-complete`) |
| PHASE 8 | Flutter Customer Application | `done` | Autentikasi Sanctum, Beranda/Paket/Galeri API, Booking form + summary + UUID idempotency + `409`, Booking Saya + detail timeline, Edit Profil/Password, WhatsApp deep link, 35 Flutter tests + analyze + debug APK lulus (checkpoint `b23ad9c`, tag `phase-8-complete`) |
| PHASE 9 | Flutter Admin Application | `done` | Dashboard 11 KPI real-time, Booking search/filter/status + dialog `409`, Package CRUD + reorder fasilitas + upload `<= 5 MB` + arsip aman, Klien read-only, Profil Admin, 56/56 Flutter tests + analyze + format + debug APK lulus (checkpoint `c2006e1`, tag `phase-9-complete`) |
| PHASE 10 | Integrasi End-to-End dan Quality Assurance | `done` | Live E2E di perangkat Android fisik `2312FPCA6G` <-> Laravel (`:8010`) <-> MySQL `wasana_test` lulus Skenario A–E; 3 bug integrasi diperbaiki; 44/44 backend SQLite & MySQL + Pint + 58/58 Flutter test + analyze + debug APK lulus |
| PHASE 11 | Security, Performance, dan Production Readiness | `done` | Hardening CORS (`CORS_ALLOWED_ORIGINS`), Sanctum expiration (`SANCTUM_TOKEN_EXPIRATION` menit), `LOG_DAILY_DAYS=30`, exception `APP_DEBUG=false`, anti path traversal upload/image, validasi HTTPS production Flutter, backup-restore MySQL terisolasi, benchmark lokal bebas N+1, 51/51 backend (SQLite & MySQL) + Pint + 58/58 Flutter test + analyze + debug APK lulus |
| PHASE 12 | Deployment Backend | `in_progress` | **Stage A (Preflight Audit) selesai:** kompatibilitas PHP `^8.3`, 79 paket `composer.lock`, `.htaccess`, `BookingService` MySQL `GET_LOCK`, seeders, storage, & DNS `163.223.227.5` / HTTPS `200 OK` teraudit. Menunggu SSH/cPanel **Stage B** (`php -v`, `php -m`, upload limits, MySQL prod DB, Document Root keluar `public_html`, Force HTTPS Redirect) |
| PHASE 13 | Android Build, Signing, dan Release Candidate | `pending` | — |
| PHASE 14 | iOS Build dan App Store Preparation | `pending` | Terbatas pada Windows (butuh macOS/Xcode untuk build) |
| PHASE 15 | Final Review, Handover, dan Definition of Done | `pending` | — |

## Perubahan Utama (PHASE 8)

- **Utilitas & Android Manifest:**
  - Memperbarui [AndroidManifest.xml](../mobile/android/app/src/main/AndroidManifest.xml) dengan `<queries>` scheme `https` untuk `url_launcher`.
  - Menambahkan [uuid_generator.dart](../mobile/lib/core/utils/uuid_generator.dart), [whatsapp_launcher.dart](../mobile/lib/core/utils/whatsapp_launcher.dart), serta `DateFormatter.todayInJakarta()` pada [date_formatter.dart](../mobile/lib/core/utils/date_formatter.dart).
- **Customer Authentication & Session:**
  - [auth_remote_data_source.dart](../mobile/lib/features/auth/data/auth_remote_data_source.dart), [auth_repository.dart](../mobile/lib/features/auth/data/auth_repository.dart), dan pembaruan [auth_session_provider.dart](../mobile/lib/features/auth/presentation/auth_session_provider.dart) (login multi-identifier, register, restore session via `GET /api/v1/profile`, update profil, change password, logout/revoke token, cleanup `401`).
  - [login_screen.dart](../mobile/lib/features/auth/presentation/login_screen.dart), [register_screen.dart](../mobile/lib/features/auth/presentation/register_screen.dart), dan pembaruan [welcome_screen.dart](../mobile/lib/features/welcome/presentation/welcome_screen.dart).
- **Public Content (Beranda, Paket, Galeri, Kontak):**
  - [public_content_remote_data_source.dart](../mobile/lib/features/customer/home/data/public_content_remote_data_source.dart), [public_content_repository.dart](../mobile/lib/features/customer/home/data/public_content_repository.dart), [public_content_providers.dart](../mobile/lib/features/customer/home/presentation/public_content_providers.dart).
  - [home_screen.dart](../mobile/lib/features/customer/home/presentation/home_screen.dart), [package_list_screen.dart](../mobile/lib/features/customer/packages/presentation/package_list_screen.dart), [package_detail_screen.dart](../mobile/lib/features/customer/packages/presentation/package_detail_screen.dart), [gallery_screen.dart](../mobile/lib/features/customer/gallery/presentation/gallery_screen.dart), dan [contact_screen.dart](../mobile/lib/features/customer/packages/presentation/contact_screen.dart).
- **Customer Booking, Idempotency, History, & Timeline:**
  - [booking_remote_data_source.dart](../mobile/lib/features/customer/bookings/data/booking_remote_data_source.dart), [booking_repository.dart](../mobile/lib/features/customer/bookings/data/booking_repository.dart), [booking_providers.dart](../mobile/lib/features/customer/bookings/presentation/booking_providers.dart).
  - [booking_form_screen.dart](../mobile/lib/features/customer/bookings/presentation/booking_form_screen.dart), [booking_summary_screen.dart](../mobile/lib/features/customer/bookings/presentation/booking_summary_screen.dart), [booking_success_screen.dart](../mobile/lib/features/customer/bookings/presentation/booking_success_screen.dart), [my_bookings_screen.dart](../mobile/lib/features/customer/bookings/presentation/my_bookings_screen.dart), dan [my_booking_detail_screen.dart](../mobile/lib/features/customer/bookings/presentation/my_booking_detail_screen.dart).
- **Customer Profile & Routing:**
  - [profile_screen.dart](../mobile/lib/features/customer/profile/presentation/profile_screen.dart), [edit_profile_screen.dart](../mobile/lib/features/customer/profile/presentation/edit_profile_screen.dart), [change_password_screen.dart](../mobile/lib/features/customer/profile/presentation/change_password_screen.dart).
  - Memperbarui [route_names.dart](../mobile/lib/core/routing/route_names.dart), [app_routes.dart](../mobile/lib/core/routing/app_routes.dart), dan [app_router.dart](../mobile/lib/app/app_router.dart) (serta menghapus placeholder customer PHASE 7).
- **Tests & Dokumentasi:**
  - Menambahkan [auth_repository_and_screens_test.dart](../mobile/test/features/auth/auth_repository_and_screens_test.dart), [home_packages_gallery_test.dart](../mobile/test/features/customer/home_packages_gallery_test.dart), [booking_flow_and_history_test.dart](../mobile/test/features/customer/booking_flow_and_history_test.dart), serta memperbarui [app_routes_guard_test.dart](../mobile/test/core/routing/app_routes_guard_test.dart), [formatters_test.dart](../mobile/test/core/utils/formatters_test.dart), dan [widget_test.dart](../mobile/test/widget_test.dart).
  - Membuat [mobile-customer.md](mobile-customer.md), [mobile-authentication.md](mobile-authentication.md), [mobile-booking.md](mobile-booking.md), [testing.md](testing.md), dan memperbarui [mobile-navigation.md](mobile-navigation.md) & [development.md](development.md).

## Perubahan Utama (PHASE 9)

- **Dependency, iOS Permission, Model, & Utilitas:**
  - Menambahkan `image_picker: ^1.2.4` pada [pubspec.yaml](../mobile/pubspec.yaml) dan `NSPhotoLibraryUsageDescription` di [Info.plist](../mobile/ios/Runner/Info.plist).
  - Memperbarui [booking_status.dart](../mobile/lib/shared/models/booking_status.dart) (`allowedTransitions` & `canTransitionTo`), [booking_model.dart](../mobile/lib/shared/models/booking_model.dart) (`packageCrewCountSnapshot`), dan [whatsapp_launcher.dart](../mobile/lib/core/utils/whatsapp_launcher.dart) (`adminContactCoupleMessage` & `adminContactClientMessage`).
- **Admin Dashboard & Role Routing:**
  - [admin_dashboard_remote_data_source.dart](../mobile/lib/features/admin/dashboard/data/admin_dashboard_remote_data_source.dart), [admin_dashboard_repository.dart](../mobile/lib/features/admin/dashboard/data/admin_dashboard_repository.dart), [admin_dashboard_providers.dart](../mobile/lib/features/admin/dashboard/presentation/admin_dashboard_providers.dart), dan [admin_dashboard_screen.dart](../mobile/lib/features/admin/dashboard/presentation/admin_dashboard_screen.dart).
  - Memperbarui [route_names.dart](../mobile/lib/core/routing/route_names.dart), [app_routes.dart](../mobile/lib/core/routing/app_routes.dart), dan [app_router.dart](../mobile/lib/app/app_router.dart) dengan 7 rute detail/form/profil admin serta menghapus 5 placeholder admin PHASE 7.
- **Admin Booking Management & Konflik `409`:**
  - [admin_booking_remote_data_source.dart](../mobile/lib/features/admin/bookings/data/admin_booking_remote_data_source.dart), [admin_booking_repository.dart](../mobile/lib/features/admin/bookings/data/admin_booking_repository.dart), [admin_booking_providers.dart](../mobile/lib/features/admin/bookings/presentation/admin_booking_providers.dart).
  - [admin_bookings_screen.dart](../mobile/lib/features/admin/bookings/presentation/admin_bookings_screen.dart), [admin_booking_detail_screen.dart](../mobile/lib/features/admin/bookings/presentation/admin_booking_detail_screen.dart), dan [admin_booking_status_dialog.dart](../mobile/lib/features/admin/bookings/presentation/admin_booking_status_dialog.dart).
- **Admin Package CRUD, Reorder Fasilitas, & Upload Gambar:**
  - [package_image_picker_service.dart](../mobile/lib/features/admin/packages/data/package_image_picker_service.dart) (`PackageImageValidator` JPEG/PNG/WebP `<= 5 MB` & `AdminImagePickerService`), [admin_package_remote_data_source.dart](../mobile/lib/features/admin/packages/data/admin_package_remote_data_source.dart) (`POST` + `_method=PATCH` multipart saat edit dengan gambar), [admin_package_repository.dart](../mobile/lib/features/admin/packages/data/admin_package_repository.dart), dan [admin_package_providers.dart](../mobile/lib/features/admin/packages/presentation/admin_package_providers.dart).
  - [admin_packages_screen.dart](../mobile/lib/features/admin/packages/presentation/admin_packages_screen.dart), [admin_package_detail_screen.dart](../mobile/lib/features/admin/packages/presentation/admin_package_detail_screen.dart), dan [admin_package_form_screen.dart](../mobile/lib/features/admin/packages/presentation/admin_package_form_screen.dart).
- **Admin Client Management (Read-Only) & Profil Admin:**
  - [admin_client_remote_data_source.dart](../mobile/lib/features/admin/clients/data/admin_client_remote_data_source.dart), [admin_client_repository.dart](../mobile/lib/features/admin/clients/data/admin_client_repository.dart), [admin_client_providers.dart](../mobile/lib/features/admin/clients/presentation/admin_client_providers.dart).
  - [admin_clients_screen.dart](../mobile/lib/features/admin/clients/presentation/admin_clients_screen.dart), [admin_client_detail_screen.dart](../mobile/lib/features/admin/clients/presentation/admin_client_detail_screen.dart), dan [admin_profile_screen.dart](../mobile/lib/features/admin/profile/presentation/admin_profile_screen.dart).
- **Tests & Dokumentasi PHASE 9:**
  - Menambahkan [admin_dashboard_and_auth_test.dart](../mobile/test/features/admin/admin_dashboard_and_auth_test.dart), [admin_bookings_test.dart](../mobile/test/features/admin/admin_bookings_test.dart), [admin_packages_test.dart](../mobile/test/features/admin/admin_packages_test.dart), dan [admin_clients_and_profile_test.dart](../mobile/test/features/admin/admin_clients_and_profile_test.dart), serta memperbarui [widget_test.dart](../mobile/test/widget_test.dart) dan [auth_repository_and_screens_test.dart](../mobile/test/features/auth/auth_repository_and_screens_test.dart).
  - Membuat [mobile-admin.md](mobile-admin.md), [mobile-admin-bookings.md](mobile-admin-bookings.md), [mobile-admin-packages.md](mobile-admin-packages.md), [mobile-admin-clients.md](mobile-admin-clients.md), serta memperbarui [mobile-navigation.md](mobile-navigation.md), [mobile-architecture.md](mobile-architecture.md), [testing.md](testing.md), dan [development.md](development.md).

## Perubahan Utama (PHASE 10)

- **Perbaikan Bug Integrasi & Regression Tests:**
  - Menambahkan `android:usesCleartextTraffic="true"` khusus pada manifest `debug` ([debug/AndroidManifest.xml](../mobile/android/app/src/debug/AndroidManifest.xml)) dan `profile` ([profile/AndroidManifest.xml](../mobile/android/app/src/profile/AndroidManifest.xml)) tanpa membuka cleartext pada `release`.
  - Memperbaiki resolusi URL media dinamis terhadap origin request lokal/emulator di [PublicMediaUrl.php](../backend/app/Support/PublicMediaUrl.php) serta meneruskan `$request` di [PackageResource.php](../backend/app/Http/Resources/PackageResource.php), [AdminPackageResource.php](../backend/app/Http/Resources/AdminPackageResource.php), [GalleryResource.php](../backend/app/Http/Resources/GalleryResource.php), dan [PublicSettingResource.php](../backend/app/Http/Resources/PublicSettingResource.php), ditambah regression test di [PublicApiTest.php](../backend/tests/Feature/PublicApiTest.php).
  - Memperbaiki invalidasi cache lintas-sesi pada [booking_providers.dart](../mobile/lib/features/customer/bookings/presentation/booking_providers.dart), [public_content_providers.dart](../mobile/lib/features/customer/home/presentation/public_content_providers.dart), [admin_dashboard_providers.dart](../mobile/lib/features/admin/dashboard/presentation/admin_dashboard_providers.dart), [admin_booking_providers.dart](../mobile/lib/features/admin/bookings/presentation/admin_booking_providers.dart), [admin_package_providers.dart](../mobile/lib/features/admin/packages/presentation/admin_package_providers.dart), dan [admin_client_providers.dart](../mobile/lib/features/admin/clients/presentation/admin_client_providers.dart), ditambah regression test di [booking_flow_and_history_test.dart](../mobile/test/features/customer/booking_flow_and_history_test.dart).
- **Live End-to-End Android Integration Suite:**
  - Menambahkan `integration_test` SDK di [pubspec.yaml](../mobile/pubspec.yaml) dan menulis [app_e2e_test.dart](../mobile/integration_test/app_e2e_test.dart) yang memverifikasi langsung Skenario A–E, upload foto multipart, konflik tanggal `409`, pembatasan akses `403`/`404`, dan pemulihan/pencabutan token `401` pada perangkat Android fisik `2312FPCA6G`.
- **Dokumentasi QA & Laporan Pengujian:**
  - Memperbarui [testing.md](testing.md), [development.md](development.md), dan [progress.md](progress.md).

## Pengujian dan Hasil yang Dijalankan (PHASE 10)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| Laravel Pint (`php vendor/bin/pint --test`) | **Lulus** | `result: passed` (exit code `0`) |
| Backend Feature & Unit Tests (SQLite `:memory:`) | **Lulus** | `44` tests, `459` assertions, `38576ms`, exit code `0` |
| Backend Feature & Unit Tests (MySQL `wasana_test`) | **Lulus** | `44` tests, `459` assertions, `13109ms`, exit code `0` |
| `dart format lib test integration_test` | **Lulus** | `119` files checked (exit code `0`) |
| `flutter analyze` | **Lulus** | `No issues found! (ran in 19.5s)` (exit code `0`) |
| `flutter test` | **Lulus** | **58/58 tests passed** (`01:04 +58: All tests passed!`, `1m27s`, exit code `0`) |
| Live Android E2E (`integration_test/app_e2e_test.dart`) | **Lulus** | Perangkat `2312FPCA6G` (`qsvobutg4xwomjrk`) <-> Laravel `:8010` <-> MySQL `wasana_test`: `02:02 +1: All tests passed!` (`4m30s`, exit code `0`) |
| `flutter build apk --debug` | **Lulus** | `Running Gradle task 'assembleDebug'... 187.5s` -> `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`208.337.828` bytes, exit code `0`) |
| Database Development (`wasana`) | **Utuh** | Tidak disentuh (`users=0`, `bookings=0`, `packages=3`); seluruh E2E & test MySQL dijalankan pada `wasana_test` |

## Blocker dan Batasan yang Masih Berlaku

1. **Build & Pengujian iOS (PHASE 14):** Terbatas pada Windows 11 (memerlukan macOS/Xcode).
2. **Android Emulator Lokal (`Medium_Phone_API_37.0`):** Gagal online via ADB (`adb offline`), sehingga pengujian Android langsung dijalankan pada **perangkat fisik `2312FPCA6G` (Android 16)**.
3. **Verifikasi Picker Galeri OS & Aplikasi Eksternal:** Pengiriman multipart diuji live ke Laravel dengan `_FakePickedXFile`; ketuk galeri OS Android manual, aplikasi WhatsApp pihak ketiga eksternal, serta uji toggle jaringan offline fisik di UI belum diotomasi.
4. **Deployment Live HTTPS (PHASE 12) & Signing Release Android (PHASE 13):** Belum dieksekusi pada PHASE 11 (mengikuti batasan scope; panduan & template `.env.production.example` sudah disiapkan).

## Perubahan Utama & Pengujian (PHASE 11)

- **Hardening Keamanan & Konfigurasi Production:**
  - Menambahkan [cors.php](../backend/config/cors.php) berbasis `CORS_ALLOWED_ORIGINS` (dipisah koma, default `[]` pada `APP_ENV=production`), whitelist method & header (`Idempotency-Key`, `Authorization`, dll.), serta [backend/.env.production.example](../backend/.env.production.example) dan pembaruan [backend/.env.example](../backend/.env.example) + [.gitignore](../.gitignore).
  - Memverifikasi `SANCTUM_TOKEN_EXPIRATION` (satuan menit: `43200` = 30 hari, contoh `720` = 12 jam) & menyempurnakan fallback string kosong di [sanctum.php](../backend/config/sanctum.php), serta menyelaraskan variabel retensi log harian `LOG_DAILY_DAYS=30` agar terhubung langsung dengan [logging.php](../backend/config/logging.php) (`default 14` hari bila tidak diisi).
  - Memperkuat sanitasi `HttpExceptionInterface` dan `500` handler non-debug di [bootstrap/app.php](../backend/bootstrap/app.php).
  - Menambahkan proteksi path traversal & skema berbahaya (`..`, `\`, control chars, `javascript:`, `data:`, `file://`) pada string `image` di [BasePackageRequest.php](../backend/app/Http/Requests/Api/V1/Admin/BasePackageRequest.php) dan [AdminPackageService.php](../backend/app/Services/AdminPackageService.php).
  - Mengoptimalkan query [AdminDashboardService.php](../backend/app/Services/AdminDashboardService.php) dengan proyeksi kolom eksplisit (`select([...])`) pada `recentBookings` dan `upcomingEvents`.
  - Menegakkan URL `https://` pada mode `AppEnvironment.production` di [app_config.dart](../mobile/lib/core/config/app_config.dart) beserta unit test di [app_config_and_network_test.dart](../mobile/test/core/config/app_config_and_network_test.dart).
- **Verifikasi Backup & Restore MySQL + Benchmark & Regression Tests:**
  - Dump & restore end-to-end database `wasana` (`24.948` bytes) -> `wasana_restore_test` terverifikasi identik (kemudian DB & file `.sql` uji dibersihkan), dan symlink `backend/public/storage` terverifikasi aktif ke `backend/storage/app/public`.
  - Benchmark baseline single-request MySQL `wasana_test` (bukan load test): seluruh 8 endpoint utama merespons `2.35 ms`–`28.05 ms` rata-rata (maks `31.75 ms`) dengan `1`–`8` query konstan `O(1)`.
  - Menambahkan [SecurityAndProductionReadinessTest.php](../backend/tests/Feature/SecurityAndProductionReadinessTest.php); Laravel Pint `passed`, backend SQLite `51/51` (`585` assertions, `4483ms`), backend MySQL `wasana_test` `51/51` (`585` assertions, `14138ms`), `dart format lib test integration_test` (`119` files, exit `0`; termasuk perapian whitespace [booking_flow_and_history_test.dart](../mobile/test/features/customer/booking_flow_and_history_test.dart)), `flutter analyze` `No issues found!` (`exit 0`), `flutter test` `58/58 passed` (`exit 0`), `flutter build apk --debug` berhasil (`74.1s`, `exit 0`).
- **Dokumentasi PHASE 11:**
  - Membuat [security-review.md](security-review.md), [performance-review.md](performance-review.md), [deployment.md](deployment.md), serta memperbarui [security.md](security.md) dan [progress.md](progress.md).

## Langkah Berikutnya (PHASE 12 — Stage B)

1. Verifikasi **SSH & PHP CLI** di server AnymHost (`Kisaki Client` / `163.223.227.3` atau `api.wasana.web.id`): `php -v` (`>= 8.3`), `php -m`, `which composer`, dan batas PHP Selector (`upload_max_filesize >= 8M`, `post_max_size >= 16M`, `memory_limit >= 128M`).
2. Buat database & user MySQL production melalui cPanel, arahkan Document Root `api.wasana.web.id` keluar `public_html` (`.../backend/public`), serta aktifkan **Force HTTPS Redirect** pada `api.wasana.web.id`.
3. Lanjutkan **Stage C** (deploy Laravel, `.env` server, `migrate --force`, seeder aman, `wasana:create-admin`) lalu **Stage D** (live production tests A–G).
