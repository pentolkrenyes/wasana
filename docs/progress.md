# Progress Proyek — WASANA Mobile

Terakhir diperbarui: `2026-12-29` (`Asia/Jakarta`)

## Fase Aktif

- **PHASE 5 — Backend Booking Engine** -> **DONE**
- Siap berlanjut ke **PHASE 6 — Backend Admin API dan Business Rules**

## Status Seluruh Fase

| Fase | Nama Fase | Status | Catatan |
|---|---|---|---|
| PHASE 0 | Discovery, Audit Repository, dan Technical Plan | `done` | Audit repo, tool, Laragon/MySQL, dan technical plan selesai |
| PHASE 1 | Bootstrap Repository dan Project Setup | `done` | Seluruh acceptance criteria & build debug APK Android lulus |
| PHASE 2 | Database Schema, Model, Seeder, dan Relasi | `done` | Schema MySQL, relasi Eloquent, seeder, command admin aman, & test database lulus (checkpoint `758a3c9`) |
| PHASE 3 | Backend Authentication dan Role Authorization | `done` | Laravel Sanctum (`v4.5.0`), register/login/logout/profile/password, role middleware, rate limiting (checkpoint `69afd88`, tag `phase-3-complete`) |
| PHASE 4 | Backend Public API: Settings, Packages, dan Gallery | `done` | Endpoint publik `settings`, `packages`, `packages/{id}`, `gallery`, anti-N+1 (checkpoint `a26bf3d`, tag `phase-4-complete`) |
| PHASE 5 | Backend Booking Engine | `done` | Customer booking, snapshot, `WSN` code, idempotency SHA-256, admin booking status/search/filter, 3-layer date locking, 40 test (SQLite & MySQL) + parallel MySQL race test lulus |
| PHASE 6 | Backend Admin API dan Business Rules | `pending` | Berikutnya (dashboard summary, paket CRUD, data klien) |
| PHASE 7 | Flutter Foundation dan Design System | `pending` | — |
| PHASE 8 | Flutter Customer Application | `pending` | — |
| PHASE 9 | Flutter Admin Application | `pending` | — |
| PHASE 10 | Integrasi End-to-End dan Quality Assurance | `pending` | — |
| PHASE 11 | Security, Performance, dan Production Readiness | `pending` | — |
| PHASE 12 | Deployment Backend | `pending` | — |
| PHASE 13 | Android Build, Signing, dan Release Candidate | `pending` | — |
| PHASE 14 | iOS Build dan App Store Preparation | `pending` | Terbatas pada Windows (butuh macOS/Xcode untuk build) |
| PHASE 15 | Final Review, Handover, dan Definition of Done | `pending` | — |

## Perubahan Utama (PHASE 5)

- **Migrasi Inkremental & Model:**
  - Menambahkan [2026_12_29_000007_add_booking_engine_columns_to_bookings_table.php](../backend/database/migrations/2026_12_29_000007_add_booking_engine_columns_to_bookings_table.php) (`idempotency_hash` dan `confirmed_event_date` nullable unique).
  - Memperbarui [Booking.php](../backend/app/Models/Booking.php) dengan sinkronisasi otomatis `confirmed_event_date` pada `booted()` dan scope `filterListing()`.
- **Domain Exceptions, Generator, & Service:**
  - [BookingConflictException.php](../backend/app/Exceptions/BookingConflictException.php) (`409 Conflict`: `BOOKING_DATE_CONFLICT` / `IDEMPOTENCY_CONFLICT`) & [InvalidBookingTransitionException.php](../backend/app/Exceptions/InvalidBookingTransitionException.php) (`422`), ditangani seragam pada [bootstrap/app.php](../backend/bootstrap/app.php).
  - [BookingCodeGenerator.php](../backend/app/Support/BookingCodeGenerator.php) menghasilkan kode unik `WSN-YYYYMMDD-XXXXXX`.
  - [BookingService.php](../backend/app/Services/BookingService.php): transaksi booking customer, snapshot paket/harga/fasilitas, log status awal, idempotency SHA-256 (`200` replay / `409` mismatch / `201` baru), serta update status admin dengan transisi enum `BookingStatus`, catatan wajib pembatalan dari `confirmed`, dan penguncian 3 lapis (MySQL `GET_LOCK`, ordered `lockForUpdate()`, `UNIQUE confirmed_event_date`).
- **Requests, Resources, Controllers, & Routes:**
  - Requests: [StoreBookingRequest.php](../backend/app/Http/Requests/Api/V1/Booking/StoreBookingRequest.php), [CustomerBookingIndexRequest.php](../backend/app/Http/Requests/Api/V1/Booking/CustomerBookingIndexRequest.php), [AdminBookingIndexRequest.php](../backend/app/Http/Requests/Api/V1/Admin/AdminBookingIndexRequest.php), [UpdateBookingStatusRequest.php](../backend/app/Http/Requests/Api/V1/Admin/UpdateBookingStatusRequest.php).
  - Resources: [CustomerBookingResource.php](../backend/app/Http/Resources/CustomerBookingResource.php), [AdminBookingResource.php](../backend/app/Http/Resources/AdminBookingResource.php), [BookingStatusLogResource.php](../backend/app/Http/Resources/BookingStatusLogResource.php), [AdminBookingStatusLogResource.php](../backend/app/Http/Resources/AdminBookingStatusLogResource.php).
  - Controllers & Routes: [CustomerBookingController.php](../backend/app/Http/Controllers/Api/V1/CustomerBookingController.php), [AdminBookingController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminBookingController.php), dan pembaruan [routes/api.php](../backend/routes/api.php).
- **Tests & Dokumentasi:**
  - [BookingEngineTest.php](../backend/tests/Feature/BookingEngineTest.php) mencakup seluruh 30+ skenario wajib (customer booking, validasi, snapshot, isolasi `404`, idempotency, admin management, enum transitions, `internal_note` privacy, dan double booking protection).
  - Membuat [booking-workflow.md](booking-workflow.md) serta memperbarui [api.md](api.md), [database.md](database.md), [security.md](security.md), [development.md](development.md), dan [README.md](../README.md).

## Pengujian dan Hasil yang Dijalankan (PHASE 5)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `php artisan migrate --force` (MySQL `wasana`) | **Lulus** | `2026_12_29_000007_add_booking_engine_columns_to_bookings_table` diterapkan inkremental tanpa `migrate:fresh` |
| `php artisan route:list --path=api` | **Lulus** | 20 route `/api/v1/*` aktif |
| `./vendor/bin/pint` & `./vendor/bin/pint --test` | **Lulus** | `passed` |
| `php artisan test` (SQLite `:memory:`) | **Lulus** | `40 passed, 357 assertions` (`12.02s`) |
| `php artisan test` (MySQL `wasana_test`) | **Lulus** | `40 passed, 357 assertions` (`16.87s`) |
| Uji concurrency paralel multi-proses (MySQL `wasana_test`) | **Lulus** | 2 proses paralel konfirmasi tanggal sama: `1 OK` (`W2`) + `1 CONFLICT_409 BOOKING_DATE_CONFLICT` (`W1`), `CONFIRMED_COUNT=1`; 2 proses paralel `Idempotency-Key` sama: `1 CREATED` + `1 REPLAY` kode booking sama, `ROW_COUNT=1` |

## Blocker dan Keputusan yang Menunggu

1. **Build iOS (PHASE 14):** Terbatas pada Windows 11 (memerlukan macOS/Xcode).
2. **Aset & medsos resmi WASANA:** Galeri placeholder dan field opsional `app_settings` menunggu data resmi pemilik proyek.

## Langkah Berikutnya

1. Menyimpan checkpoint Git PHASE 5 (bila diperlukan), lalu melanjutkan ke **PHASE 6 — Backend Admin API dan Business Rules**:
   - `GET /api/v1/admin/dashboard` (ringkasan agregasi dashboard).
   - `GET /api/v1/admin/packages`, `POST`, `PUT`, `DELETE` (arsip/nonaktifkan tanpa merusak histori).
   - `GET /api/v1/admin/clients`, `GET /api/v1/admin/clients/{id}` (tanpa password/hash).
