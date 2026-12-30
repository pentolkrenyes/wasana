# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-30` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 16 — Direct APK Distribution & Automatic Update Notification** -> **`in_progress` (Website Live `v1.0.1+2`, Rilis Baru `v1.0.2+3` Siap Unggah)**:
  - Website distribusi (`https://wasana.web.id/download/`), `version.json`, dan `wasana-1.0.1-2.apk` sudah **LIVE** dan mengembalikan `HTTP 200 OK`.
  - Pembaruan lanjutan (default `API_BASE_URL` -> `https://api.wasana.web.id`, `PackageHeaderPhoto` blur bawah foto + tombol `Lihat Detail` & `Booking` di dalam bingkai `PackageCard`, serta bottom `NavigationBar` menempel rapat ke tepi bawah) sudah dikompilasi menjadi Signed Release APK **`v1.0.2+3`** (`wasana-1.0.2-3.apk`, `59.154.280` bytes, SHA-256 `915d1fe9...`).
  - **Langkah Berikutnya:** Unggah `%USERPROFILE%\Documents\WASANA-Releases\wasana-1.0.2-3.apk` ke `/public_html/wasana.web.id/download/releases/` lalu unggah `version.json` terbaru ke `/public_html/wasana.web.id/download/version.json` agar pengguna `v1.0.1+2` mendapat notifikasi pembaruan ke `v1.0.2+3`.
- **PHASE 15 — Final Review, Handover, dan Definition of Done** -> **`done`** (`f2585ea`, tag `phase-15-complete`). Overall MVP iOS tetap **`Partially Completed` / `Blocked`** di PHASE 14 sampai tersedia host macOS Sequoia 15.6+ & Xcode 26+, Apple Developer Account, serta iPhone uji.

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
| PHASE 12 | Deployment Backend | `done` | Laravel API production aktif HTTPS di `https://api.wasana.web.id` (`https://api.wasana.web.id/api/v1/health` membalas `200 OK`, PHP `8.3.38`), DB production terhubung, auth/booking/idempotency/status update/logout terverifikasi |
| PHASE 13 | Android Build, Signing, dan Release Candidate | `done` | Backup `wasana_prod_post_admin_20261230_010612.sql.gz` diamankan ke luar repo; `AppConfig` menormalisasi `https://api.wasana.web.id` tanpa duplikasi `/api/v1`; perbaikan tombol kembali Android 16 (`PopScope`, `ShellBackNavigationScope`, `context.push` auth) lulus `flutter analyze`, `63/63 flutter test`, & live `integration_test/back_navigation_e2e_test.dart` pada Xiaomi `2312FPCA6G`; Signed Release APK (`56.898.350` bytes, `apksigner` SHA-256 valid) terpasang pada Xiaomi `2312FPCA6G` dan lulus uji akhir langsung (back navigation, customer login, customer packages, admin login, admin dashboard: OK); Signed AAB (`55.472.304` bytes, `jarsigner` valid) terverifikasi |
| PHASE 14 | iOS Build dan App Store Preparation | `in_progress` | **Partially Completed (`Blocked` pada Build/Signing):** Audit `mobile/ios/` (SPM `FlutterGeneratedPluginSwiftPackage`, `com.wasana.wasanaMobile`, `WASANA`, iOS `15.0`), penambahan `ITSAppUsesNonExemptEncryption=false` di `Info.plist`, audit permission (`NSPhotoLibraryUsageDescription` saja, WhatsApp via `https://wa.me`), `*.ipa`/`*.xcarchive/` di `.gitignore`, `flutter analyze` + `63/63 flutter test` PASS, & [build-ios.md](build-ios.md) lengkap + checklist App Store Connect; **build Simulator/Archive/IPA & uji iPhone diblokir ketiadaan macOS Sequoia 15.6+/Xcode 26+, Apple Developer Account, serta ketidakkompatibelan resmi MacBook Pro 2015 (maks Monterey)** |
| PHASE 14.5 | Official Branding, App Icon & Animated Splash | `done` | Implementasi logo resmi [wasana_icon_rounded.webp](../mobile/assets/branding/wasana_icon_rounded.webp) & `wasana_logo_foreground.png`; Android launcher + adaptive icon (`0.42` safe-zone); iOS AppIcon 15 PNG RGB opaque (`#F9F4EA`) + LaunchScreen `#F9F4EA`; native splash Android API <31 & 31+ (`values-v31/styles.xml`); animated `SplashScreen` (`FadeTransition` + `ScaleTransition` + 3 dots `#4B2E1E`/`#C9A45C`) tanpa tagline *Wedding Organizer*; hardening startup session; `flutter analyze` (`No issues found`), **67/67 flutter test PASS**, Debug APK (`208.3 MB`), Signed Release APK (`56.1 MB`, terpasang & berjalan di Xiaomi `2312FPCA6G`), Signed Release AAB (`54.7 MB`), & [branding-and-splash.md](branding-and-splash.md) |
| PHASE 15 | Final Review, Handover, dan Definition of Done | `done` | Audit menyeluruh Customer/Admin/Backend/DB/Security/Artifacts/UI; Pint `passed` + `51/51` PHPUnit (`585` assertions) PASS; `dart format` (`124 files`) + `flutter analyze` (`No issues found!`) + **67/67 Flutter test PASS**; `aapt2`/`apksigner`/`jarsigner` APK (`58.793.372` bytes) & AAB (`57.340.134` bytes) valid; probe live `https://api.wasana.web.id` (`health`, `settings`, `packages`) `200 OK`; [architecture.md](architecture.md), [handover.md](handover.md), [distribution-roadmap.md](distribution-roadmap.md), & pembaruan [README.md](../README.md) selesai; **overall MVP dicatat `Partially Completed` secara jujur karena build/uji iOS PHASE 14 masih `Blocked`** |
| PHASE 16 | Direct APK Distribution & Automatic Update Notification | `in_progress` | Website `https://wasana.web.id/download/` & `wasana-1.0.1-2.apk` sudah LIVE (`HTTP 200 OK`); update default API (`https://api.wasana.web.id`), card paket (`PackageHeaderPhoto` blur bawah & tombol di dalam bingkai), dan bottom navbar rapat sudah lulus `flutter analyze` + **79/79 Flutter tests PASS**, dikompilasi ke Signed Release APK `v1.0.2+3` (`59.154.280` bytes, SHA-256 `915d1fe9...`, `apksigner` `1868ea75...` valid); menunggu upload `wasana-1.0.2-3.apk` + `version.json` terbaru ke cPanel |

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

## Perubahan Utama & Status (PHASE 13 — `done`)

- **Keamanan Repository & Backup Database Production:**
  - Memindahkan file sensitif `wasana_prod_post_admin_20261230_010612.sql.gz` (`4.019` bytes) ke penyimpanan privat di luar repository (`C:\Users\USER\Documents\Alam\Kuliah\wasana-private-backups\wasana_prod_post_admin_20261230_010612.sql.gz`) dengan verifikasi SHA-256 identik serta menambahkan `*.sql` & `*.sql.gz` pada [.gitignore](../.gitignore).
- **Konfigurasi Production API & Android Release Signing:**
  - Memperbarui [app_config.dart](../mobile/lib/core/config/app_config.dart) agar normalisasi `--dart-define=API_BASE_URL` mendukung `https://api.wasana.web.id` maupun `https://api.wasana.web.id/api/v1` menjadi `https://api.wasana.web.id/api/v1` tanpa duplikasi, serta menegakkan `https://` pada mode `production` maupun `--release` (`kReleaseMode`), ditambah unit tests di [app_config_and_network_test.dart](../mobile/test/core/config/app_config_and_network_test.dart).
  - Mengonfigurasi release signing eksternal (`mobile/android/key.properties` / `WASANA_KEYSTORE_*`) pada [build.gradle.kts](../mobile/android/app/build.gradle.kts) yang menolak build release tanpa signing key valid; memperkuat [mobile/.gitignore](../mobile/.gitignore) (`key.properties`, `*.jks`, `*.keystore`).
  - Membuat keystore PKCS12 RSA-2048 (`wasana_upload`, SHA-256 `18:68:EA:75:D7:EF:02:1B:55:97:FB:E3:2B:35:A8:08:9A:6E:33:0B:A3:2A:28:10:DE:68:1F:2F:76:08:91:75`) beserta backup di luar repository (`C:\Users\USER\Documents\Alam\Kuliah\wasana-signing\` & `C:\Users\USER\Documents\Alam\Kuliah\wasana-private-backups\android-signing\`).
- **Build Artifact Awal & Verifikasi Signing (Baseline `a7c41e1`):**
  - `flutter build apk --debug --dart-define=API_BASE_URL=https://api.wasana.web.id` -> `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`208.337.828` bytes, exit `0`).
  - Pemasangan awal sempat tertahan `INSTALL_FAILED_USER_RESTRICTED` saat layar perangkat `Dozing`, kemudian terselesaikan setelah perbaikan navigasi & instalasi ulang pada perangkat aktif.
- **Perbaikan Navigasi Tombol Kembali Android 16, Final Build, & Uji Perangkat Fisik:**
  - Menambahkan [navigation_back_provider.dart](../mobile/lib/core/routing/navigation_back_provider.dart) (`guestEnteredFromWelcomeProvider`, `navigateBackOrFallback`) serta widget bersama [shell_back_navigation_scope.dart](../mobile/lib/shared/widgets/shell_back_navigation_scope.dart) (`PopScope` + riwayat tab berurutan hingga tab akar) pada [customer_shell.dart](../mobile/lib/features/customer/shell/customer_shell.dart) dan [admin_shell.dart](../mobile/lib/features/admin/shell/admin_shell.dart).
  - Mengubah perpindahan rute auth di [welcome_screen.dart](../mobile/lib/features/welcome/presentation/welcome_screen.dart) (`context.push` + pencatatan asal tamu dari `/welcome`), menambahkan `PopScope` dan fallback aman pada [login_screen.dart](../mobile/lib/features/auth/presentation/login_screen.dart), [register_screen.dart](../mobile/lib/features/auth/presentation/register_screen.dart), [booking_success_screen.dart](../mobile/lib/features/customer/bookings/presentation/booking_success_screen.dart), serta fallback `navigateBackOrFallback` pada [booking_summary_screen.dart](../mobile/lib/features/customer/bookings/presentation/booking_summary_screen.dart), [my_booking_detail_screen.dart](../mobile/lib/features/customer/bookings/presentation/my_booking_detail_screen.dart), [package_detail_screen.dart](../mobile/lib/features/customer/packages/presentation/package_detail_screen.dart), [profile_screen.dart](../mobile/lib/features/customer/profile/presentation/profile_screen.dart), dan [admin_profile_screen.dart](../mobile/lib/features/admin/profile/presentation/admin_profile_screen.dart).
  - Menambahkan regression test [back_navigation_test.dart](../mobile/test/core/routing/back_navigation_test.dart) (`TargetPlatform.android` memverifikasi `SystemNavigator.setFrameworkHandlesBack` & `SystemNavigator.pop`) serta [back_navigation_e2e_test.dart](../mobile/integration_test/back_navigation_e2e_test.dart).
  - Memperbarui artefak rilis production (`https://api.wasana.web.id`): `app-release.apk` (`56.898.350` bytes / ~`54.3 MB`, `apksigner` SHA-256 valid, izin minimal hanya `INTERNET`) dan `app-release.aab` (`55.472.304` bytes / ~`52.9 MB`, `jarsigner -verify` valid).
  - Hasil verifikasi final PHASE 13: `dart format` (`123 files`, `0 changed`), `flutter analyze` (`No issues found!`), `flutter test` (**63/63 PASS**), live physical device `integration_test/back_navigation_e2e_test.dart` pada Xiaomi `2312FPCA6G` <-> `https://api.wasana.web.id` (**PASS**), Release APK terpasang di Xiaomi `2312FPCA6G` (`Success`), dan uji akhir langsung oleh pengguna lulus (Back navigation: OK, Customer login: OK, Customer packages: OK, Admin login: OK, Admin dashboard: OK).
- **Dokumentasi:**
  - Membuat [build-android.md](build-android.md) dan memperbarui [progress.md](progress.md).

## Perubahan Utama & Status (PHASE 14 — `Partially Completed` / `Blocked` pada Build & Signing)

- **Audit Lingkungan & Kompatibilitas Apple:**
  - Host kerja aktif: **Windows 11** (`Flutter 3.50.4`, `Dart 3.14.4`). Tidak ada macOS, Xcode, maupun CocoaPods pada lingkungan ini.
  - Perangkat Mac yang pernah dicatat pemilik proyek (**MacBook Pro 2015, 16 GB RAM, 128 GB SSD**) hanya kompatibel resmi hingga **macOS Monterey (12)**, sedangkan persyaratan Apple App Store Connect mulai **28 April 2026** mewajibkan **Xcode 26+** / **iOS 26 SDK+** yang memerlukan minimal **macOS Sequoia 15.6+** (atau macOS Tahoe 26.2+ untuk Xcode 26.4+), serta kapasitas SSD 128 GB tidak mencukupi untuk Xcode modern beserta Simulator/DerivedData.
- **Audit & Penyempurnaan Source Configuration iOS:**
  - Memverifikasi proyek iOS di `mobile/ios/`: menggunakan **Swift Package Manager (`FlutterGeneratedPluginSwiftPackage`, `swift-tools-version: 5.9`, `.iOS("15.0")`)** tanpa `Podfile`, `PRODUCT_BUNDLE_IDENTIFIER = com.wasana.wasanaMobile` (`com.wasana.wasanaMobile.RunnerTests` untuk test target), `CFBundleDisplayName = WASANA`, `IPHONEOS_DEPLOYMENT_TARGET = 15.0`, `TARGETED_DEVICE_FAMILY = "1,2"`, `CODE_SIGN_STYLE = Automatic` (belum ada `DEVELOPMENT_TEAM` / Apple Developer Account).
  - Menambahkan `<key>ITSAppUsesNonExemptEncryption</key><false/>` pada [Info.plist](../mobile/ios/Runner/Info.plist) untuk kepatuhan Export Compliance standar HTTPS/Keychain tanpa dialog manual App Store Connect, serta mempertahankan `NSPhotoLibraryUsageDescription` dan ATS ketat (tanpa `NSAllowsArbitraryLoads`).
  - Memverifikasi aset iOS: `Icon-App-1024x1024@1x.png` (`1024x1024` `Format24bppRgb` bebas alpha) & `LaunchImage.png` (`1x1`) masih berupa placeholder default Flutter — didokumentasikan agar aset logo resmi WASANA diserahkan sebelum distribusi App Store.
  - Menambahkan `*.ipa` dan `*.xcarchive/` pada [.gitignore](../.gitignore) dan memperluas unit test `TargetPlatform.iOS` pada [app_config_and_network_test.dart](../mobile/test/core/config/app_config_and_network_test.dart).
- **Verifikasi Pengujian (Windows Host):**
  - `dart format lib test integration_test`: `123 files (0 changed)`.
  - `flutter analyze --no-pub`: `No issues found!`.
  - `flutter test --no-pub`: **`63/63 PASS`**.
  - Build iOS Simulator, Archive/IPA, CocoaPods (`pod --version`), dan pengujian iPhone fisik: **Not Run / Blocked** (butuh macOS Sequoia 15.6+ + Xcode 26+ dan Apple Developer Account).
- **Dokumentasi:**
  - Membuat [build-ios.md](build-ios.md) (16 poin termasuk persiapan App Store Connect, troubleshooting, serta opsi Mac kompatibel / macOS CI cloud build) dan memperbarui [progress.md](progress.md).

## Perubahan Utama & Status (PHASE 14.5 — `done`)

- **Aset Branding Resmi & Pengolahan Platform:**
  - Menyimpan master lossless `1024×1024` RGBA WebP dari aset resmi pemilik proyek di [wasana_icon_rounded.webp](../mobile/assets/branding/wasana_icon_rounded.webp) serta mengekstrak foreground transparan presisi di [wasana_logo_foreground.png](../mobile/assets/branding/wasana_logo_foreground.png).
  - Memperbarui Android launcher icon (`mipmap-*/ic_launcher.png`), Android adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml` + `mipmap-*/ic_launcher_foreground.png` safe-zone `0.42` di atas `#F9F4EA`), dan drawable splash (`drawable-*/splash_logo.png` & `drawable-*/splash_icon_v31.png` safe-zone `0.40`).
  - Memperbarui 15 ukuran iOS AppIcon ([AppIcon.appiconset](../mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json)) berformat RGB opaque penuh `#F9F4EA` (tanpa alpha channel, tanpa rounded corner manual) dan [LaunchImage.imageset](../mobile/ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json) (`220/440/660 px`).
- **Native Splash & Animated Splash Flutter:**
  - Menambahkan `colors.xml` (`#F9F4EA`), `launch_background.xml`, `styles.xml`, dan konfigurasi Android 12+ SplashScreen API ([values-v31/styles.xml](../mobile/android/app/src/main/res/values-v31/styles.xml) & [values-night-v31/styles.xml](../mobile/android/app/src/main/res/values-night-v31/styles.xml)), serta menyelaraskan [LaunchScreen.storyboard](../mobile/ios/Runner/Base.lproj/LaunchScreen.storyboard) & [Main.storyboard](../mobile/ios/Runner/Base.lproj/Main.storyboard) iOS ke `#F9F4EA`.
  - Membangun ulang [splash_screen.dart](../mobile/lib/features/splash/presentation/splash_screen.dart) (`WasanaColors.brandCream` `#F9F4EA`, `FadeTransition` + `ScaleTransition` pada `wasana_logo_foreground.png`, 3 loading dots `#4B2E1E`/`#C9A45C`, tanpa tulisan *Wedding Organizer*), memperketat error handling startup pada `restoreSession()` ([auth_session_provider.dart](../mobile/lib/features/auth/presentation/auth_session_provider.dart)), dan mengintegrasikan logo resmi pada [wasana_wordmark.dart](../mobile/lib/core/widgets/wasana_wordmark.dart), [home_screen.dart](../mobile/lib/features/customer/home/presentation/home_screen.dart), [admin_dashboard_screen.dart](../mobile/lib/features/admin/dashboard/presentation/admin_dashboard_screen.dart), [customer_shell.dart](../mobile/lib/features/customer/shell/customer_shell.dart), serta [admin_shell.dart](../mobile/lib/features/admin/shell/admin_shell.dart).
- **Verifikasi & Artefak (PHASE 14.5):**
  - `dart format lib test integration_test` (`124 files`), `flutter analyze --no-pub` (`No issues found!`), dan `flutter test --no-pub` (**`67/67 PASS`**, termasuk [splash_screen_test.dart](../mobile/test/features/splash/splash_screen_test.dart) & [widget_test.dart](../mobile/test/widget_test.dart)).
  - Debug APK (`208.339.442` bytes), Signed Release APK (`58.793.372` bytes, `apksigner` SHA-256 valid), dan Signed Release AAB (`57.340.134` bytes, `jarsigner -verify` valid) berhasil dibangun; Signed Release APK terpasang & berjalan di Xiaomi `2312FPCA6G` (`Success`, `MainActivity` aktif).
  - Dokumentasi lengkap tersedia di [branding-and-splash.md](branding-and-splash.md).

## Perubahan Utama & Verifikasi Akhir (PHASE 15 — `done`)

- **Audit Menyeluruh Sistem, Fitur, & Keamanan:**
  - Mengaudit fitur **Customer** (`20` komponen: Welcome, Register, Login, Logout, Beranda, Paket, Detail Paket, Galeri, Profil, Edit Profil, Ubah Password, Booking Form, Summary, Success, Riwayat Booking, Detail Booking, WhatsApp deep link, Loading/Empty/Error/Success states) serta fitur **Admin** (Login, Dashboard 11 KPI, Booking list/filter/search/detail/status/409, Klien read-only, Paket CRUD/upload/arsip, Profil/Logout; galeri & `app_settings` dikelola seeder/DB sesuai batasan MVP).
  - Mengaudit backend Laravel 13 (`29` API routes pada `/api/v1`, `BookingService` SHA-256 idempotency + snapshot + 3-layer double booking lock, `EnsureUserHasRole`, rate limit, `PublicMediaUrl`, sanitasi error `APP_DEBUG=false`, `config/cors.php`, `config/sanctum.php`) dan memverifikasi live HTTPS API `https://api.wasana.web.id/api/v1/health`, `/settings`, dan `/packages` (`200 OK`, `Asia/Jakarta`).
  - Memverifikasi artefak Android via `aapt2` & `apksigner` / `jarsigner`: `com.wasana.wasana_mobile`, `versionCode=1`, `versionName=1.0.0`, `minSdk=24`, `targetSdk=36`, label `WASANA`, permission minimal `INTERNET`, bebas `debuggable`/`usesCleartextTraffic` di rilis, Debug APK `208.339.442` bytes, Release APK `58.793.372` bytes, Release AAB `57.340.134` bytes.
- **Verifikasi Final Suite Pengujian:**
  - Backend Laravel Pint (`php vendor/bin/pint --test`): **`passed`**
  - Backend PHPUnit (`php artisan test`): **`51/51 PASS`** (`585` assertions, `62.67s`, SQLite `:memory:`)
  - Flutter Formatter (`dart format --output=none --set-exit-if-changed lib test integration_test`): **`124 files (0 changed)`**
  - Flutter Analyze (`flutter analyze --no-pub`): **`No issues found!`** (`26.1s`)
  - Flutter Test (`flutter test --no-pub`): **`67/67 PASS`**
- **Dokumentasi Serah Terima & Distribusi:**
  - Menambahkan [architecture.md](architecture.md), [handover.md](handover.md) (20 bagian serah terima operasional), dan [distribution-roadmap.md](distribution-roadmap.md) (rencana Google Play Store AAB, Direct APK download, sistem update versi/in-app update, iOS TestFlight/App Store, & klarifikasi `.exe` Windows Desktop).
  - Memperbarui [README.md](../README.md) dan [progress.md](progress.md).

## Perubahan Utama & Verifikasi (PHASE 16 — `in_progress` / `Partially Completed`)

- **Audit Domain & Hosting:**
  - `wasana.web.id` (A `163.223.227.5`, HTTPS `200 OK`, LiteSpeed) hanya berisi folder bawaan `cgi-bin/` dan `php.ini` tanpa website eksisting; `https://wasana.web.id/download/` saat ini mengembalikan `HTTP 404` dan siap menampung subdirektori `/public_html/wasana.web.id/download/` tanpa mengganggu `api.wasana.web.id`.
  - `wasana.my.id` tidak ter-resolve di DNS publik (`curl (6) Could not resolve host`).
- **Paket Website Distribusi Direct APK (`distribution/website/`):**
  - [index.html](../distribution/website/index.html), [how-to-install.html](../distribution/website/how-to-install.html), [.htaccess](../distribution/website/.htaccess) (`Options -Indexes`, redirect HTTPS, `no-cache` untuk `version.json`, `immutable` untuk `releases/*.apk`), [version.json](../distribution/website/version.json), salinan logo resmi [wasana_icon_rounded.webp](../distribution/website/assets/wasana_icon_rounded.webp), dan [releases/README.md](../distribution/website/releases/README.md) (tanpa file APK di Git).
- **Skrip Release & Staging (`scripts/prepare-direct-apk-release.ps1`):**
  - Memverifikasi sertifikat APK via `apksigner` (`1868ea75d7ef021b5597fbe32b35a8089a6e330ba32a2810de681f2f76089175`), package/version via `aapt2` (`com.wasana.wasana_mobile`, `1.0.1`, `versionCode=2`), menghitung SHA-256 & byte size, dan men-staging `wasana-1.0.1-2.apk` + `version.json` ke `%USERPROFILE%\Documents\WASANA-Releases\`.
- **Fitur Update Checker Flutter (`mobile/lib/features/update/`):**
  - Menambahkan `package_info_plus ^10.2.2`, konfigurasi `UPDATE_MANIFEST_URL` & validasi domain resmi `wasana.web.id` di [app_config.dart](../mobile/lib/core/config/app_config.dart), serta [app_constants.dart](../mobile/lib/core/constants/app_constants.dart).
  - Mengimplementasikan [app_update_info.dart](../mobile/lib/features/update/domain/app_update_info.dart), [app_update_remote_data_source.dart](../mobile/lib/features/update/data/app_update_remote_data_source.dart) (Dio khusus tanpa Bearer token), [app_update_repository.dart](../mobile/lib/features/update/data/app_update_repository.dart), [app_update_providers.dart](../mobile/lib/features/update/presentation/app_update_providers.dart), [update_available_dialog.dart](../mobile/lib/features/update/presentation/widgets/update_available_dialog.dart), [update_available_banner.dart](../mobile/lib/features/update/presentation/widgets/update_available_banner.dart), [update_settings_section.dart](../mobile/lib/features/update/presentation/widgets/update_settings_section.dart), dan [app_update_listener.dart](../mobile/lib/features/update/presentation/widgets/app_update_listener.dart) pada `WelcomeScreen`, `CustomerShell`, `AdminShell`, `CustomerHomeScreen`, `AdminDashboardScreen`, `CustomerProfileScreen`, `AdminProfileScreen`, dan `ContactScreen`.
- **Pengujian, Build, & Uji Upgrade Perangkat:**
  - `dart format lib test integration_test` (`133 files`, `0 changed`), `flutter analyze --no-pub` (`No issues found!`), dan `flutter test --no-pub` (**`78/78 PASS`**, termasuk 11 unit & widget test baru di [app_update_test.dart](../mobile/test/features/update/app_update_test.dart)).
  - `flutter build apk --debug` PASS (`359.9s`).
  - `flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id` PASS (`335.1s`, `app-release.apk` tersimpan & terverifikasi sebagai `wasana-1.0.1-2.apk` ukuran `59.072.356` bytes, SHA-256 `08003d06baa9a7314f27ad56520b6ccc10a617ca592dda43ad0efdea594c52af`).
  - Uji upgrade langsung di Xiaomi `2312FPCA6G` (`qsvobutg4xwomjrk`) via `adb install -r` di atas aplikasi `v1.0.0+1` tanpa `adb uninstall`: `Performing Streamed Install -> Success`, `versionCode=2`, `versionName=1.0.1`, `firstInstallTime=2026-12-30 08:56:18` tetap utuh, `MainActivity` berjalan (`pid=1416`).
- **Dokumentasi:**
  - Membuat [direct-apk-distribution.md](direct-apk-distribution.md) serta memperbarui [distribution-roadmap.md](distribution-roadmap.md), [build-android.md](build-android.md), [handover.md](handover.md), [README.md](../README.md), dan [progress.md](progress.md).

  - **Verifikasi Live & Rilis Lanjutan `v1.0.2+3`:**
    - `https://wasana.web.id/download/`, `version.json`, dan `wasana-1.0.1-2.apk` diverifikasi **LIVE (`HTTP 200 OK`)**.
    - Pembaruan `AppConfig` (default `https://api.wasana.web.id`), `PackageHeaderPhoto` (blur bawah foto & tombol `Lihat Detail` + `Booking` di dalam `PackageCard`), serta bottom `NavigationBar` rapat ke tepi bawah (`CustomerShell`, `AdminShell`) lulus `dart format` (`133` files), `flutter analyze --no-pub` (`No issues found!`), dan **`79/79` Flutter test PASS**.
    - Rilis Signed Release APK **`v1.0.2+3`** selesai dibangun (`289.1s`) dan di-stage ke `%USERPROFILE%\Documents\WASANA-Releases\wasana-1.0.2-3.apk` (`59.154.280` bytes, SHA-256 `915d1fe976dfb1e1faf3e2a19d30d4135acf98c4b8956975a8acdb728a71d134`, `apksigner` `1868ea75...` valid) bersama [version.json](../distribution/website/version.json).

## Langkah Berikutnya

1. Unggah `%USERPROFILE%\Documents\WASANA-Releases\wasana-1.0.2-3.apk` ke `/public_html/wasana.web.id/download/releases/` terlebih dahulu, lalu unggah `C:\Users\USER\Documents\WASANA-Releases\version.json` ke `/public_html/wasana.web.id/download/version.json` untuk memublikasikan pembaruan `v1.0.2+3` ke website dan pengguna `v1.0.1+2`.
2. Untuk menuntaskan sisi iOS (**PHASE 14**), siapkan host Mac yang mendukung **macOS Sequoia 15.6+ & Xcode 26+** (atau layanan macOS CI yang disetujui) serta **Apple Developer Account**.
