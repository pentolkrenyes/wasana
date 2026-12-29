# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 8 — Flutter Customer Application** -> **DONE**
- Siap menyimpan checkpoint Git PHASE 8 lalu berlanjut ke **PHASE 9 — Flutter Admin Application**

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
| PHASE 8 | Flutter Customer Application | `done` | Autentikasi Sanctum, Beranda/Paket/Galeri API, Booking form + summary + UUID idempotency + `409`, Booking Saya + detail timeline, Edit Profil/Password, WhatsApp deep link, 35 Flutter tests + analyze + debug APK lulus |
| PHASE 9 | Flutter Admin Application | `pending` | Berikutnya (setelah checkpoint Git PHASE 8 bila diminta) |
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

## Pengujian dan Hasil yang Dijalankan (PHASE 8)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `dart format .` | **Lulus** | `Formatted 96 files (0 changed) in 0.67 seconds.` |
| `flutter analyze` | **Lulus** | `No issues found! (ran in 18.1s)` |
| `flutter test` | **Lulus** | **35/35 tests passed** (`All tests passed!` dalam `32s`) — mencakup Auth/Session, Home/Packages/Gallery API, Form/Summary/Idempotency/`409`/`422`, My Bookings & Timeline, Profile/Edit/Logout, WhatsApp URI, dan Router Guard |
| `flutter build apk --debug` | **Lulus** | `Running Gradle task 'assembleDebug'... 166.1s` -> `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`204.115.059` bytes) |
| Integritas Backend (`git status --short backend/`) | **Bersih** | Tidak ada file backend PHASE 1–6 yang berubah |
| `flutter devices` | **Info** | Hanya desktop Windows, Chrome, dan Edge terdeteksi (belum ada perangkat/emulator Android aktif; pengujian perangkat fisik disiapkan untuk runtime live) |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):** Terbatas pada Windows 11 (memerlukan macOS/Xcode).
2. **Perangkat/Emulator Android Fisik:** Belum ada target Android yang tersambung/berjalan pada host saat verifikasi PHASE 8; verifikasi penuh runtime menggunakan `flutter test` terintegrasi HTTP stub, sedangkan pengujian live terhadap Laravel server di perangkat/emulator dapat langsung dilakukan dengan `flutter run --dart-define=API_BASE_URL=...`.

## Langkah Berikutnya

1. Menunggu instruksi checkpoint Git **PHASE 8** (`phase-8-complete`) bila diperlukan.
2. Melanjutkan **PHASE 9 — Flutter Admin Application** (mengintegrasikan 12 layar Admin WASANA ke endpoint `/api/v1/admin/*`).
