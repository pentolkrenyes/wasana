# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 6 — Backend Admin API dan Business Rules** -> **DONE**
- Siap menyimpan checkpoint Git PHASE 6 lalu berlanjut ke **PHASE 7 — Flutter Foundation dan Design System**

## Status Seluruh Fase

| Fase | Nama Fase | Status | Catatan |
|---|---|---|---|
| PHASE 0 | Discovery, Audit Repository, dan Technical Plan | `done` | Audit repo, tool, Laragon/MySQL, dan technical plan selesai |
| PHASE 1 | Bootstrap Repository dan Project Setup | `done` | Seluruh acceptance criteria & build debug APK Android lulus |
| PHASE 2 | Database Schema, Model, Seeder, dan Relasi | `done` | Schema MySQL, relasi Eloquent, seeder, command admin aman, & test database lulus (checkpoint `758a3c9`) |
| PHASE 3 | Backend Authentication dan Role Authorization | `done` | Laravel Sanctum (`v4.5.0`), register/login/logout/profile/password, role middleware, rate limiting (checkpoint `69afd88`, tag `phase-3-complete`) |
| PHASE 4 | Backend Public API: Settings, Packages, dan Gallery | `done` | Endpoint publik `settings`, `packages`, `packages/{id}`, `gallery`, anti-N+1 (checkpoint `a26bf3d`, tag `phase-4-complete`) |
| PHASE 5 | Backend Booking Engine | `done` | Booking customer, snapshot, `WSN`, idempotency SHA-256, status & 3-layer date locking (checkpoint `952d446`, tag `phase-5-complete`) |
| PHASE 6 | Backend Admin API dan Business Rules | `done` | Dashboard agregasi DB, CRUD & arsip paket + upload gambar 5MB, manajemen klien read-only, 44 test (SQLite & MySQL) + Pint + HTTP probe lulus |
| PHASE 7 | Flutter Foundation dan Design System | `pending` | Berikutnya (setelah checkpoint Git PHASE 6) |
| PHASE 8 | Flutter Customer Application | `pending` | — |
| PHASE 9 | Flutter Admin Application | `pending` | — |
| PHASE 10 | Integrasi End-to-End dan Quality Assurance | `pending` | — |
| PHASE 11 | Security, Performance, dan Production Readiness | `pending` | — |
| PHASE 12 | Deployment Backend | `pending` | — |
| PHASE 13 | Android Build, Signing, dan Release Candidate | `pending` | — |
| PHASE 14 | iOS Build dan App Store Preparation | `pending` | Terbatas pada Windows (butuh macOS/Xcode untuk build) |
| PHASE 15 | Final Review, Handover, dan Definition of Done | `pending` | — |

## Perubahan Utama (PHASE 6)

- **Model & Relasi:** Menambahkan relasi `latestBooking()` (`latestOfMany()`) pada [User.php](../backend/app/Models/User.php) untuk menghindari N+1 pada daftar klien.
- **Admin Dashboard:**
  - [AdminDashboardService.php](../backend/app/Services/AdminDashboardService.php), [AdminDashboardResource.php](../backend/app/Http/Resources/AdminDashboardResource.php), [AdminDashboardController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminDashboardController.php).
  - Statistik agregasi DB (`total_clients`, `total_bookings`, `active_bookings`, breakdown 7 status, `upcoming_events` khusus `confirmed >= hari ini` zona `Asia/Jakarta`, `active_packages`), `status_summary`, 5 `recent_bookings`, dan 5 `upcoming_events`.
- **Admin Package Management:**
  - [AdminPackageService.php](../backend/app/Services/AdminPackageService.php), [AdminPackageResource.php](../backend/app/Http/Resources/AdminPackageResource.php), [AdminPackageController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminPackageController.php).
  - Requests: [AdminPackageIndexRequest.php](../backend/app/Http/Requests/Api/V1/Admin/AdminPackageIndexRequest.php), [BasePackageRequest.php](../backend/app/Http/Requests/Api/V1/Admin/BasePackageRequest.php), [StorePackageRequest.php](../backend/app/Http/Requests/Api/V1/Admin/StorePackageRequest.php), [UpdatePackageRequest.php](../backend/app/Http/Requests/Api/V1/Admin/UpdatePackageRequest.php).
  - Slug unik otomatis, validasi integer Rupiah & crew positif, update fasilitas dalam transaksi tanpa mengubah snapshot booking lama, upload gambar `JPEG`/`PNG`/`WebP` maks 5 MB ke disk `public` (hapus file lama hanya setelah commit sukses), serta arsip aman (`is_active = false` + `SoftDeletes`, tanpa `forceDelete`).
- **Admin Client Management (Read-Only):**
  - [AdminClientService.php](../backend/app/Services/AdminClientService.php), [AdminClientResource.php](../backend/app/Http/Resources/AdminClientResource.php), [AdminClientDetailResource.php](../backend/app/Http/Resources/AdminClientDetailResource.php), [AdminClientIndexRequest.php](../backend/app/Http/Requests/Api/V1/Admin/AdminClientIndexRequest.php), [AdminClientController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminClientController.php).
  - Filter role `customer` saja, search nama/WhatsApp/email, filter tanggal registrasi, pagination `per_page <= 50`, riwayat booking & breakdown status lengkap tanpa field sensitif.
- **Routes, Tests, & Dokumentasi:**
  - Mendaftarkan 9 endpoint admin baru pada [routes/api.php](../backend/routes/api.php).
  - Membuat [AdminApiTest.php](../backend/tests/Feature/AdminApiTest.php).
  - Memperbarui [api.md](api.md), [security.md](security.md), dan [development.md](development.md).

## Pengujian dan Hasil yang Dijalankan (PHASE 6)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `php artisan route:list --path=api` | **Lulus** | 29 route `/api/v1/*` aktif |
| `./vendor/bin/pint` & `./vendor/bin/pint --test` | **Lulus** | `passed` |
| `php artisan test` (SQLite `:memory:`) | **Lulus** | `44 passed, 457 assertions` (`14.44s`) |
| `php artisan test` (MySQL `wasana_test`) | **Lulus** | `44 passed, 457 assertions` (`22.57s`) |
| Live HTTP probe (`php artisan serve` ke `wasana_test`) | **Lulus** | `/admin/dashboard` tanpa token `401`, dengan token `200`; `/admin/packages` list, `POST`, `PATCH is_active=false`, `DELETE`; `/admin/clients` & `/admin/clients/{id}` `200` |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):** Terbatas pada Windows 11 (memerlukan macOS/Xcode).
2. **Aset & medsos resmi WASANA:** Galeri placeholder dan field opsional `app_settings` menunggu materi resmi pemilik proyek.

## Langkah Berikutnya

1. Menunggu instruksi checkpoint Git PHASE 6 (`phase-6-complete`).
2. Melanjutkan **PHASE 7 — Flutter Foundation dan Design System** (theme, Dio client + interceptor token, Secure Storage, error mapper, GoRouter role guard, formatter Rupiah & tanggal Indonesia, model/DTO, dan reusable UI widgets).
