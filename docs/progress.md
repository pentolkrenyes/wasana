# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 9 — Flutter Admin Application** -> **DONE**
- Siap menyimpan checkpoint Git PHASE 9 (bila diminta) lalu berlanjut ke **PHASE 10 — Integrasi End-to-End dan Quality Assurance**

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
| PHASE 9 | Flutter Admin Application | `done` | Dashboard 11 KPI real-time, Booking search/filter/status + dialog `409`, Package CRUD + reorder fasilitas + upload `<= 5 MB` + arsip aman, Klien read-only, Profil Admin, 56/56 Flutter tests + analyze + format + debug APK lulus |
| PHASE 10 | Integrasi End-to-End dan Quality Assurance | `pending` | — |
| PHASE 11 | Security, Performance, dan Production Readiness | `pending` | — |
| PHASE 12 | Deployment Backend | `pending` | — |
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

## Pengujian dan Hasil yang Dijalankan (PHASE 9)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `dart format .` | **Lulus** | `Formatted 118 files (0 changed) in 2.09 seconds.` (exit code `0`) |
| `flutter analyze` | **Lulus** | `No issues found! (ran in 4.4s)` (exit code `0`) |
| `flutter test` | **Lulus** | **56/56 tests passed** (`00:50 +56: All tests passed!`, durasi `1m5s`, exit code `0`) — mencakup seluruh unit, repository, provider, widget, Customer App, & Admin App |
| `flutter build apk --debug` | **Lulus** | `Running Gradle task 'assembleDebug'... 283.3s` -> `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`204.424.613` bytes, exit code `0`) |
| Integritas Backend (`git status --short backend/`) | **Bersih** | Tidak ada file backend PHASE 1–6 yang berubah |
| `flutter devices` | **Info** | Terdeteksi Windows desktop, Chrome, dan Edge (belum ada perangkat/emulator Android aktif; verifikasi live end-to-end dijadwalkan pada PHASE 10) |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):** Terbatas pada Windows 11 (memerlukan macOS/Xcode).
2. **Perangkat/Emulator Android Fisik:** Belum ada target Android yang tersambung/berjalan pada host saat verifikasi PHASE 9; seluruh pengujian API admin dan navigasi diuji via adapter HTTP mock, sedangkan pengujian live terintegrasi server Laravel dilakukan pada PHASE 10.

## Langkah Berikutnya

1. Menunggu instruksi checkpoint Git **PHASE 9** (`phase-9-complete`) bila diminta.
2. Melanjutkan **PHASE 10 — Integrasi End-to-End dan Quality Assurance** (pengujian Skenario A–E pada server backend & target Android).
