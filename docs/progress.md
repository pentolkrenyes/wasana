# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 3 — Backend Authentication dan Role Authorization** -> **DONE**
- Siap berlanjut ke **PHASE 4 — Backend Public API: Settings, Packages, dan Gallery**

## Status Seluruh Fase

| Fase | Nama Fase | Status | Catatan |
|---|---|---|---|
| PHASE 0 | Discovery, Audit Repository, dan Technical Plan | `done` | Audit repo, tool, Laragon/MySQL, dan technical plan selesai |
| PHASE 1 | Bootstrap Repository dan Project Setup | `done` | Seluruh acceptance criteria & build debug APK Android lulus |
| PHASE 2 | Database Schema, Model, Seeder, dan Relasi | `done` | Schema MySQL, relasi Eloquent, seeder, command admin aman, & test database lulus (checkpoint Git `758a3c9`) |
| PHASE 3 | Backend Authentication dan Role Authorization | `done` | Laravel Sanctum (`v4.5.0`), register/login/logout/profile/password, role middleware, rate limiting, 28 test (SQLite & MySQL) lulus |
| PHASE 4 | Backend Public API: Settings, Packages, dan Gallery | `pending` | Berikutnya |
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

## Perubahan Utama (PHASE 3)

- **Git Checkpoint:** Menyimpan commit `758a3c9` (`chore: checkpoint phase 0-2 setup and database schema`) sebelum memulai PHASE 3.
- **Sanctum & Migrasi Inkremental:**
  - Memasang `laravel/sanctum v4.5.0` dan mempublish [sanctum.php](../backend/config/sanctum.php) (`expiration` default `43200` menit / 30 hari).
  - Menjalankan migrasi inkremental `2026_12_29_104715_create_personal_access_tokens_table` pada MySQL `wasana` tanpa `migrate:fresh`.
  - Menambahkan trait `HasApiTokens` pada [User.php](../backend/app/Models/User.php).
- **Auth, Profile, & Role Guard:**
  - [ApiResponse.php](../backend/app/Support/ApiResponse.php) & pembaruan [PhoneNormalizer.php](../backend/app/Support/PhoneNormalizer.php).
  - [UserResource.php](../backend/app/Http/Resources/UserResource.php) (tanpa field sensitif `password` / `remember_token`).
  - [AuthService.php](../backend/app/Services/AuthService.php) (registrasi memaksa role `customer`, login email/nomor WA ternormalisasi, pencabutan token saat logout & ganti password).
  - Form Requests: [RegisterRequest.php](../backend/app/Http/Requests/Api/V1/Auth/RegisterRequest.php), [LoginRequest.php](../backend/app/Http/Requests/Api/V1/Auth/LoginRequest.php), [UpdateProfileRequest.php](../backend/app/Http/Requests/Api/V1/Auth/UpdateProfileRequest.php), [ChangePasswordRequest.php](../backend/app/Http/Requests/Api/V1/Auth/ChangePasswordRequest.php) (menolak input `role` dengan `prohibited`).
  - Middleware: [EnsureUserHasRole.php](../backend/app/Http/Middleware/EnsureUserHasRole.php) (`role` alias pada [bootstrap/app.php](../backend/bootstrap/app.php) beserta JSON exception formatting).
  - Controllers & Routes: [AuthController.php](../backend/app/Http/Controllers/Api/V1/AuthController.php), [ProfileController.php](../backend/app/Http/Controllers/Api/V1/ProfileController.php), [routes/api.php](../backend/routes/api.php) (`register`, `login`, `logout`, `logout-all`, `profile`, `change-password`, `profile/password`, `admin/auth-check`).
  - Rate Limiters: `login`, `register`, dan `change-password` pada [AppServiceProvider.php](../backend/app/Providers/AppServiceProvider.php).
- **Tests & Dokumentasi:**
  - [AuthAndRoleTest.php](../backend/tests/Feature/AuthAndRoleTest.php) mencakup 16 skenario wajib registrasi, login, logout, profile, role guard, ganti password, anti privilege escalation, dan rate limiting.
  - Membuat [api.md](api.md), [authentication.md](authentication.md), dan [security.md](security.md).

## Pengujian dan Hasil yang Dijalankan (PHASE 3)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `php artisan migrate --force` (MySQL `wasana`) | **Lulus** | `2026_12_29_104715_create_personal_access_tokens_table` (`238.48ms`) |
| `php artisan route:list --path=api` | **Lulus** | 10 route `/api/v1/*` terdaftar sesuai kontrak |
| `./vendor/bin/pint` & `./vendor/bin/pint --test` | **Lulus** | `passed` |
| `php artisan test` (SQLite `:memory:`) | **Lulus** | `28 passed, 176 assertions` (`10.95s`) |
| `php artisan test` (MySQL `wasana_test`) | **Lulus** | `28 passed, 176 assertions` (`15.02s`) |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):** Masih terbatas pada Windows 11 (memerlukan macOS/Xcode untuk kompilasi iOS).
2. **Aset & akun medsos resmi WASANA:** Galeri menggunakan `[Placeholder]` dan `instagram`/`tiktok` di `app_settings` menunggu data resmi pemilik proyek.

## Langkah Berikutnya

1. Melanjutkan **PHASE 4 — Backend Public API: Settings, Packages, dan Gallery**:
   - Endpoint publik `GET /api/v1/settings`, `GET /api/v1/packages`, `GET /api/v1/packages/{id}`, dan `GET /api/v1/gallery`.
   - API Resources konsisten, penyembunyian paket nonaktif, urutan fasilitas, dan feature tests publik.
