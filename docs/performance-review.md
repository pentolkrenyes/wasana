# Laporan Performance Review & Optimasi — WASANA Mobile & Backend

Tanggal evaluasi: `2026-12-29` (`Asia/Jakarta`)
Fase: **PHASE 11 — Security, Performance, dan Production Readiness**
Lingkungan benchmark database: MySQL `8.0.30` (`wasana_test` pada `127.0.0.1:3306`) & PHP `8.3.30`

---

## 1. Benchmark Aktual Endpoint API (MySQL `wasana_test`)

Pengukuran dilakukan menggunakan dataset uji pada `wasana_test` (8 paket beserta fitur terurut, 18 item galeri aktif, 10 customer, 30 booking beserta log status, setelah 1x warm-up run, dihitung rata-rata & maksimum dari 5 eksekusi per endpoint melalui HTTP Kernel Laravel dengan `DB::enableQueryLog()`):

| Endpoint | HTTP | Total Query (termasuk auth Sanctum) | Rata-rata (ms) | Maksimum (ms) | Ukuran Payload (bytes) | Status |
|---|---|---|---|---|---|---|
| `GET /api/v1/settings` | `200` | `1` | `2.35` | `2.88` | `516` | Optimal |
| `GET /api/v1/packages` | `200` | `2` | `9.26` | `10.21` | `5.988` | Bebas N+1 |
| `GET /api/v1/gallery?per_page=12` | `200` | `2` | `5.29` | `6.01` | `3.953` | Paginated, bebas N+1 |
| `GET /api/v1/my-bookings` | `200` | `5` | `11.15` | `12.09` | `3.532` | Eager load `statusLogs` |
| `GET /api/v1/admin/dashboard` | `200` | `8` | `12.28` | `13.56` | `3.865` | Agregasi SQL + explicit column `select` |
| `GET /api/v1/admin/bookings?per_page=15` | `200` | `7` | `28.05` | `31.75` | `21.795` | Eager load `user` & `statusLogs.changer` |
| `GET /api/v1/admin/packages?per_page=15` | `200` | `5` | `17.04` | `18.09` | `7.115` | `with('features')` + `withCount('bookings')` |
| `GET /api/v1/admin/clients?per_page=15` | `200` | `5` | `14.76` | `15.17` | `4.805` | `withCount('bookings')` + `with('latestBooking')` |

Seluruh endpoint inti merespons di bawah **32 ms** dengan jumlah query konstan `O(1)` yang tidak bertambah seiring penambahan jumlah baris. Verifikasi otomatis batas jumlah query juga tercatat dalam [SecurityAndProductionReadinessTest.php](../backend/tests/Feature/SecurityAndProductionReadinessTest.php).

> [!NOTE]
> Angka di atas merupakan **baseline single-request pada lingkungan lokal** (MySQL `8.0.30`, database terisolasi `wasana_test`, 1 warm-up + 5 pengukuran hangat per endpoint), **bukan load test / stress test**. Dokumen ini belum menguji ataupun mengklaim batas kapasitas *concurrent user* pada server production.

---

## 2. Audit Eloquent Query, N+1, & Optimasi Backend (PHASE 11)

| Area | Temuan Audit | Keputusan & Implementasi |
|---|---|---|
| **Admin Dashboard (`recentBookings` & `upcomingEvents`)** | Sebelum PHASE 11, kedua query di [AdminDashboardService.php](../backend/app/Services/AdminDashboardService.php) memanggil `get()` tanpa `select()`, sehingga ikut membaca kolom `TEXT`/`JSON` besar (`venue_address`, `notes`, `internal_note`, `package_features_snapshot`) yang tidak dipakai `AdminDashboardResource`. | **Dioptimalkan pada PHASE 11:** ditambahkan proyeksi kolom eksplisit (`select([...])`) khusus kolom yang dibutuhkan dashboard. |
| **Packages & Package Detail** | [PackageController.php](../backend/app/Http/Controllers/Api/V1/PackageController.php) memakai `->active()->with('features')`; [AdminPackageController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminPackageController.php) memakai `->with('features')->withCount('bookings')`. | Tetap dipertahankan tanpa cache persisten pada `/packages` agar perubahan harga/status aktif oleh Admin langsung terlihat tanpa data stale. |
| **Bookings (Customer & Admin)** | [CustomerBookingController.php](../backend/app/Http/Controllers/Api/V1/CustomerBookingController.php) eager load `statusLogs`; [AdminBookingController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminBookingController.php) eager load `user` dan `statusLogs.changer` serta memakai paginasi (`default=15`, `max=50`). | Sudah optimal dan terproteksi dari N+1 maupun response berlebih. |
| **Client Management (Admin)** | [AdminClientService.php](../backend/app/Services/AdminClientService.php) memakai `withCount('bookings')` dan `with('latestBooking')` untuk listing, serta grouped query SQL (`GROUP BY status`) pada detail klien. | Sudah optimal; tidak ada loop query di level Resource. |
| **Gallery Public API** | [GalleryController.php](../backend/app/Http/Controllers/Api/V1/GalleryController.php) menerapkan pagination tervalidasi melalui [GalleryIndexRequest.php](../backend/app/Http/Requests/Api/V1/Public/GalleryIndexRequest.php) (`default=12`, `max=50`). | Sudah optimal untuk layar mobile. |

---

## 3. Audit Index Database MySQL (`wasana`)

Verifikasi indeks melalui `information_schema.STATISTICS` pada database `wasana` memastikan seluruh kolom relasi, filter, unik, dan sorting utama sudah memiliki indeks:

- `users`: `PRIMARY(id)`, `users_phone_unique(phone)`, `users_email_unique(email)`, `users_role_index(role)`
- `packages`: `PRIMARY(id)`, `packages_slug_unique(slug)`, `packages_is_active_index(is_active)`
- `package_features`: `PRIMARY(id)`, `package_features_package_id_sort_order_index(package_id, sort_order)`
- `bookings`: `PRIMARY(id)`, `bookings_booking_code_unique(booking_code)`, `bookings_confirmed_event_date_unique(confirmed_event_date)`, `bookings_user_id_idempotency_key_unique(user_id, idempotency_key)`, `bookings_user_id_created_at_index(user_id, created_at)`, `bookings_event_date_status_index(event_date, status)`, `bookings_event_date_index(event_date)`, `bookings_status_index(status)`, `bookings_phone_index(phone)`, `bookings_package_id_foreign(package_id)`
- `booking_status_logs`: `PRIMARY(id)`, `booking_status_logs_booking_id_created_at_index(booking_id, created_at)`, `booking_status_logs_changed_by_foreign(changed_by)`
- `galleries`: `PRIMARY(id)`, `galleries_is_active_index(is_active)`, `galleries_category_index(category)`
- `app_settings`: `PRIMARY(id)`, `app_settings_setting_key_unique(setting_key)`
- `personal_access_tokens`: `PRIMARY(id)`, `personal_access_tokens_token_unique(token)`, `personal_access_tokens_tokenable_type_tokenable_id_index(tokenable_type, tokenable_id)`, `personal_access_tokens_expires_at_index(expires_at)`

Seluruh lookup autentikasi Sanctum, filter booking per customer/admin, penguncian tanggal terkonfirmasi, serta detail fitur paket telah tercakup indeks B-Tree secara langsung sehingga tidak diperlukan migrasi perubahan skema tambahan pada PHASE 11.

---

## 4. Audit Performa & Efisiensi Aplikasi Flutter (`mobile/`)

| Komponen | Implementasi Terverifikasi | Dampak Performa & Stabilitas |
|---|---|---|
| **Debounce Pencarian Admin** | `Timer(const Duration(milliseconds: 350), ...)` terpasang konsisten pada pencarian booking ([admin_bookings_screen.dart](../mobile/lib/features/admin/bookings/presentation/admin_bookings_screen.dart)), klien ([admin_clients_screen.dart](../mobile/lib/features/admin/clients/presentation/admin_clients_screen.dart)), dan paket ([admin_packages_screen.dart](../mobile/lib/features/admin/packages/presentation/admin_packages_screen.dart)) dengan pembatalan timer di `dispose()`. | Menghindari request beruntun setiap ketikan karakter pengguna. |
| **Agregasi Beranda Paralel** | `PublicContentRepository.fetchHomeContent()` mengeksekusi `/settings`, `/packages`, dan `/gallery?page=1&per_page=6` secara paralel via `Future.wait`. | Mengurangi total waktu tunggu buka Beranda dibanding panggilan serial. |
| **Pagination & Infinite Load-More** | Galeri (`_pageSize = 12`), Booking Saya, Booking Admin, Paket Admin, dan Klien Admin menggunakan cursor/page pagination dengan guard `isLoadingMore` agar tidak memicu duplikasi request saat scroll. | Payload jaringan ringan dan memori UI terjaga. |
| **Upload Gambar Efisien & Aman** | Admin upload dibatasi maksimal `5 MB` (`JPEG`/`PNG`/`WebP`) di client (`PackageImageValidator`) sebelum dikirim ke Laravel (`max:5120`), dilengkapi error builder pada seluruh `Image.network`. | Menghindari kegagalan memori & upload berulang pada jaringan mobile. |
| **Kebersihan Cache Provider Lintas Sesi** | Provider Customer & Admin mengamati perubahan `authSessionProvider` (`user?.id` & `status`) sehingga pergantian akun tidak membawa cache sesi sebelumnya dan tidak melakukan auto-retry tak perlu pada error HTTP permanen (`retry: _noAutoRetry`). | Data selalu segar sesuai role/user aktif tanpa request retry membabi buta. |
