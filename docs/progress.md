# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 7 — Flutter Foundation dan Design System** -> **DONE**
- Siap menyimpan checkpoint Git PHASE 7 lalu berlanjut ke **PHASE 8 — Flutter Customer Application**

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
| PHASE 7 | Flutter Foundation dan Design System | `done` | Design tokens, dual theme Customer/Admin, 16 reusable widgets, Splash, GoRouter + guard, CustomerShell (4 menu) & AdminShell (5 menu), Dio + Secure Storage + ErrorMapper, formatter & validator, 20 test Flutter + analyze + debug APK lulus |
| PHASE 8 | Flutter Customer Application | `pending` | Berikutnya (setelah checkpoint Git PHASE 7 bila diminta) |
| PHASE 9 | Flutter Admin Application | `pending` | — |
| PHASE 10 | Integrasi End-to-End dan Quality Assurance | `pending` | — |
| PHASE 11 | Security, Performance, dan Production Readiness | `pending` | — |
| PHASE 12 | Deployment Backend | `pending` | — |
| PHASE 13 | Android Build, Signing, dan Release Candidate | `pending` | — |
| PHASE 14 | iOS Build dan App Store Preparation | `pending` | Terbatas pada Windows (butuh macOS/Xcode untuk build) |
| PHASE 15 | Final Review, Handover, dan Definition of Done | `pending` | — |

## Perubahan Utama (PHASE 7)

- **Design Tokens & Dual Theme (`mobile/lib/core/theme/`):**
  - [app_colors.dart](../mobile/lib/core/theme/app_colors.dart), [app_typography.dart](../mobile/lib/core/theme/app_typography.dart), [app_spacing.dart](../mobile/lib/core/theme/app_spacing.dart), [app_radii.dart](../mobile/lib/core/theme/app_radii.dart).
  - [customer_theme.dart](../mobile/lib/core/theme/customer_theme.dart) (Ivory `#F4EFE5`, White cards, Dark Brown/Black ink, Champagne Gold `#B69A70`), [admin_theme.dart](../mobile/lib/core/theme/admin_theme.dart) (Black `#100E0B` & surface gelap `#1B1612`, aksen Champagne Gold), dan fasad [app_theme.dart](../mobile/lib/core/theme/app_theme.dart).
- **Config, Storage, Network, & Errors:**
  - [app_config.dart](../mobile/lib/core/config/app_config.dart) (`--dart-define=API_BASE_URL=...`, `APP_ENV`) & [asset_config.dart](../mobile/lib/core/config/asset_config.dart) (swappable brand logo path).
  - [secure_storage_service.dart](../mobile/lib/core/storage/secure_storage_service.dart) (`FlutterSecureStorage` token & user metadata).
  - [api_client.dart](../mobile/lib/core/network/api_client.dart), [api_interceptors.dart](../mobile/lib/core/network/api_interceptors.dart) (`AuthTokenInterceptor` + dev-only `SafeLoggingInterceptor`), [api_exceptions.dart](../mobile/lib/core/network/api_exceptions.dart), [api_response.dart](../mobile/lib/core/network/api_response.dart), dan [api_error_mapper.dart](../mobile/lib/core/errors/api_error_mapper.dart).
- **Utilities & Shared DTO Models:**
  - [currency_formatter.dart](../mobile/lib/core/utils/currency_formatter.dart) (`Rp1.500.000`), [date_formatter.dart](../mobile/lib/core/utils/date_formatter.dart) (non-shifting calendar date & WIB UTC+7), [validators.dart](../mobile/lib/core/utils/validators.dart).
  - Seluruh DTO selaras backend di `mobile/lib/shared/models/` (`UserModel`, `PackageModel`, `PackageFeatureModel`, `GalleryItemModel`, `AppSettingsModel`, `BookingStatus`, `BookingStatusLogModel`, `BookingModel`, `AdminDashboardModel`, `AdminClientModel`).
- **Reusable Widgets & Layout Shell:**
  - `mobile/lib/core/widgets/`: `WasanaWordmark`, `PrimaryButton`, `SecondaryButton`, `OutlineButton`, `AppCard`, `AppTextField`, `PasswordField`, `LoadingWidget`, `EmptyState`, `ErrorState`, `StatusBadge`, `SectionHeader`, `PackageCard`, `ProfileAvatar`, `AppDivider`, `ConfirmationDialog`, serta barrel [wasana_widgets.dart](../mobile/lib/core/widgets/wasana_widgets.dart).
  - Template placeholder jujur [placeholder_page.dart](../mobile/lib/shared/widgets/placeholder_page.dart).
- **Routing, Splash, & Navigation Shells:**
  - [route_names.dart](../mobile/lib/core/routing/route_names.dart), [app_routes.dart](../mobile/lib/core/routing/app_routes.dart) (`AppRoutes.evaluateRedirect` guard), [app_router.dart](../mobile/lib/app/app_router.dart), [app_providers.dart](../mobile/lib/app/app_providers.dart), [auth_session_provider.dart](../mobile/lib/features/auth/presentation/auth_session_provider.dart), [app.dart](../mobile/lib/app/app.dart), [main.dart](../mobile/lib/main.dart).
  - [splash_screen.dart](../mobile/lib/features/splash/presentation/splash_screen.dart), [welcome_screen.dart](../mobile/lib/features/welcome/presentation/welcome_screen.dart), [customer_shell.dart](../mobile/lib/features/customer/shell/customer_shell.dart) (4 menu), [admin_shell.dart](../mobile/lib/features/admin/shell/admin_shell.dart) (5 menu), beserta seluruh placeholder screen Customer dan Admin yang bebas data statistik fiktif.
- **Tests & Dokumentasi:**
  - 5 file test baru/diperbarui: `formatters_test.dart`, `app_config_and_network_test.dart`, `app_routes_guard_test.dart`, `design_system_widgets_test.dart`, dan `widget_test.dart`.
  - Membuat [mobile-architecture.md](mobile-architecture.md), [mobile-design-system.md](mobile-design-system.md), [mobile-navigation.md](mobile-navigation.md), serta memperbarui [development.md](development.md).

## Pengujian dan Hasil yang Dijalankan (PHASE 7)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `dart format .` | **Lulus** | `Formatted 75 files (0 changed) in 0.47 seconds.` |
| `flutter analyze` | **Lulus** | `No issues found! (ran in 26.9s)` |
| `flutter test` | **Lulus** | `20 passed` (`All tests passed!` dalam `24s` — formatter, validator, config, network/401/409, DTO, guard redirect, themes, reusable widgets 320px, splash, CustomerShell 4-tab, AdminShell 5-tab & tablet `NavigationRail`) |
| `flutter build apk --debug` | **Lulus** | `Running Gradle task 'assembleDebug'... 338.1s` -> `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`203.903.441` bytes) |
| Integritas Backend (`git status --short backend/`) | **Bersih** | Tidak ada perubahan file backend PHASE 1–6 |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):** Terbatas pada Windows 11 (memerlukan macOS/Xcode).
2. **Aset & medsos resmi WASANA:** Logo resmi (`AssetConfig`) dan foto dokumentasi asli menunggu materi pemilik proyek; aplikasi menggunakan wordmark placeholder berlabel jelas.

## Langkah Berikutnya

1. Menunggu instruksi checkpoint Git **PHASE 7** (`phase-7-complete`) bila diperlukan.
2. Melanjutkan **PHASE 8 — Flutter Customer Application** (mengintegrasikan layar autentikasi, beranda, paket, galeri, pengajuan booking idempotent, riwayat `Booking Saya`, profil, dan tombol WhatsApp).
