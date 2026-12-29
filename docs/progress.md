# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 4 — Backend Public API: Settings, Packages, dan Gallery** -> **DONE**
- Siap berlanjut ke **PHASE 5 — Backend Booking Engine**

## Status Seluruh Fase

| Fase | Nama Fase | Status | Catatan |
|---|---|---|---|
| PHASE 0 | Discovery, Audit Repository, dan Technical Plan | `done` | Audit repo, tool, Laragon/MySQL, dan technical plan selesai |
| PHASE 1 | Bootstrap Repository dan Project Setup | `done` | Seluruh acceptance criteria & build debug APK Android lulus |
| PHASE 2 | Database Schema, Model, Seeder, dan Relasi | `done` | Schema MySQL, relasi Eloquent, seeder, command admin aman, & test database lulus (checkpoint `758a3c9`) |
| PHASE 3 | Backend Authentication dan Role Authorization | `done` | Laravel Sanctum (`v4.5.0`), register/login/logout/profile/password, role middleware, rate limiting (checkpoint `69afd88`, tag `phase-3-complete`) |
| PHASE 4 | Backend Public API: Settings, Packages, dan Gallery | `done` | Endpoint publik `settings`, `packages`, `packages/{id}`, `gallery`, media helper, anti-N+1, 33 test (SQLite & MySQL) lulus |
| PHASE 5 | Backend Booking Engine | `pending` | Berikutnya |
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

## Perubahan Utama (PHASE 4)

- **Helpers & Response Formatting:**
  - Memperbarui [ApiResponse.php](../backend/app/Support/ApiResponse.php) dengan helper `paginated()` untuk metadata pagination konsisten.
  - Membuat [PublicMediaUrl.php](../backend/app/Support/PublicMediaUrl.php) untuk resolusi URL gambar (`http`/`https`, Laravel `public` disk `/storage/...`, serta deteksi `placeholder://`).
- **API Resources & Validasi:**
  - Membuat [PublicSettingResource.php](../backend/app/Http/Resources/PublicSettingResource.php) dengan allowlist eksplisit `ALLOWED_KEYS`.
  - Membuat [PackageResource.php](../backend/app/Http/Resources/PackageResource.php) dan [PackageFeatureResource.php](../backend/app/Http/Resources/PackageFeatureResource.php) (`price` bertipe integer, `features` terurut).
  - Membuat [GalleryResource.php](../backend/app/Http/Resources/GalleryResource.php) (penandaan eksplisit `is_placeholder` dan `placeholder_note`).
  - Membuat [GalleryIndexRequest.php](../backend/app/Http/Requests/Api/V1/Public/GalleryIndexRequest.php) (validasi `category`, `page`, `per_page` maks `50`).
- **Controllers, Routes, & Storage:**
  - Membuat [PublicSettingController.php](../backend/app/Http/Controllers/Api/V1/PublicSettingController.php), [PackageController.php](../backend/app/Http/Controllers/Api/V1/PackageController.php), dan [GalleryController.php](../backend/app/Http/Controllers/Api/V1/GalleryController.php).
  - Mendaftarkan endpoint publik pada [routes/api.php](../backend/routes/api.php): `GET /api/v1/settings`, `GET /api/v1/packages`, `GET /api/v1/packages/{id}`, `GET /api/v1/gallery`.
  - Menjalankan `php artisan storage:link` (symlink `backend/public/storage` ter-ignore Git).
- **Tests & Dokumentasi:**
  - Membuat [PublicApiTest.php](../backend/tests/Feature/PublicApiTest.php) (verifikasi akses publik, whitelist settings, filter aktif/soft-delete paket, integer price, urutan `sort_order`, `404` detail paket, filter & pagination galeri, validasi `422`, resolusi URL/placeholder, dan pencegahan N+1 query).
  - Memperbarui [api.md](api.md) dan [development.md](development.md).

## Pengujian dan Hasil yang Dijalankan (PHASE 4)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `php artisan route:list --path=api` | **Lulus** | 14 route `/api/v1/*` terdaftar |
| `php artisan storage:link` | **Lulus** | `backend/public/storage` terhubung ke `backend/storage/app/public` |
| `./vendor/bin/pint` & `./vendor/bin/pint --test` | **Lulus** | `passed` |
| `php artisan test` (SQLite `:memory:`) | **Lulus** | `33 passed, 238 assertions` (`42.39s`) |
| `php artisan test` (MySQL `wasana_test`) | **Lulus** | `33 passed, 238 assertions` (`11.38s`) |
| Live HTTP probe (`php artisan serve` ke DB `wasana`) | **Lulus** | `/settings` `200`, `/packages` 3 paket (`1500000`, `2000000`, `2500000`), `/packages/{id}` `200` & `999999` `404`, `/gallery?per_page=2&page=1` `200`, `/gallery?category=akad` `total=1`, `/gallery?per_page=0` `422` |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):** Terbatas pada Windows 11 (memerlukan macOS/Xcode).
2. **Aset & medsos resmi WASANA:** Galeri memakai placeholder `placeholder://` (`is_placeholder: true`, `image_url: null`) dan beberapa field opsional `app_settings` (`description`, `logo`, `instagram`, `tiktok`, `contact_email`, `contact_address`, `operational_hours`) bernilai `null` hingga data resmi diisi pemilik proyek.

## Langkah Berikutnya

1. Melanjutkan **PHASE 5 — Backend Booking Engine**:
   - Generator kode booking unik `WSN`, validasi & normalisasi WA booking, snapshot paket/harga/fasilitas, idempotency anti-double-submit, status awal `pending` + log awal, serta isolasi endpoint `POST /api/v1/bookings`, `GET /api/v1/my-bookings`, dan `GET /api/v1/my-bookings/{id}`.
