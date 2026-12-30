# Arsitektur Sistem — WASANA Mobile

Dokumen ini menjelaskan arsitektur end-to-end sistem **WASANA Wedding Organizer Management System** yang menghubungkan aplikasi mobile **Flutter** (Android & iOS), **Laravel REST API**, dan database **MySQL/MariaDB**.

---

## 1. Diagram Arsitektur Tingkat Tinggi

```text
+-------------------------------------------------------------------+
|                     WASANA Mobile (Flutter 3.50)                  |
|                                                                   |
|  Animated Splash (#F9F4EA) -> Welcome -> Auth (Login / Register)  |
|                                                                   |
|  +-----------------------------+  +----------------------------+  |
|  | Customer App (Light Theme)  |  | Admin App (Dark Theme)     |  |
|  | Beranda, Paket, Galeri,     |  | Dashboard, Booking, Paket, |  |
|  | Booking Saya, Profil, WA    |  | Klien, Profil Admin        |  |
|  +--------------+--------------+  +-------------+--------------+  |
|                 |                               |                 |
|                 +---------------+---------------+                 |
|                                 |                                 |
|        Riverpod State + GoRouter Guard + FlutterSecureStorage     |
|        Dio ApiClient (HTTPS / Bearer Token / Idempotency-Key)     |
+---------------------------------+---------------------------------+
                                  |
                                  | HTTPS (/api/v1)
                                  v
+-------------------------------------------------------------------+
|                  Laravel 13 REST API (PHP 8.3)                    |
|                                                                   |
|  Rate Limiter -> Auth Sanctum -> EnsureUserHasRole (admin/cust)   |
|  FormRequest Validation -> Services & Transactions -> API Res.    |
|  Booking Engine (WSN, Snapshot, SHA-256 Idempotency, Date Lock)   |
+-----------------+-------------------------------+-----------------+
                  |                               |
                  | Eloquent + Row Lock           | Storage::disk('public')
                  v                               v
+-----------------------------------+   +---------------------------+
|         MySQL / MariaDB           |   | Laravel Public Storage    |
| users, packages, package_features |   | storage/app/public/       |
| bookings, booking_status_logs,    |   | packages/*                |
| galleries, app_settings, tokens   |   | (via public/storage link) |
+-----------------------------------+   +---------------------------+
```

---

## 2. Alur Komunikasi Flutter – Laravel – MySQL

1. **Startup & Pemulihan Sesi:**
   - Native Splash (`#F9F4EA` + logo WASANA) beralih ke Animated Splash Flutter ([splash_screen.dart](../mobile/lib/features/splash/presentation/splash_screen.dart)).
   - `AuthSessionNotifier.restoreSession()` membaca access token dari KeyStore/Keychain via [secure_storage_service.dart](../mobile/lib/core/storage/secure_storage_service.dart) (`FlutterSecureStorage`), memvalidasi ke `GET /api/v1/profile`, dan mengarahkan GoRouter berdasarkan status & role (`guest -> /welcome`, `customer -> /home`, `admin -> /admin/dashboard`).
2. **Komunikasi HTTP & Error Handling:**
   - Seluruh request berasal dari [api_client.dart](../mobile/lib/core/network/api_client.dart) dengan header `Accept: application/json`, token `Authorization: Bearer <token>` dari `AuthTokenInterceptor`, serta `SafeLoggingInterceptor` yang otomatis nonaktif di mode `release`/`production`.
   - Saat server mengembalikan `HTTP 401`, interceptor memanggil cleanup sesi lokal sehingga pengguna otomatis kembali ke layar login.
   - URL dasar produksi (`https://api.wasana.web.id`) dinormalisasi di [app_config.dart](../mobile/lib/core/config/app_config.dart) menuju `/api/v1` dan memblokir HTTP non-TLS saat release/production.
3. **Alur Booking Customer & Pencegahan Double Booking:**
   - Flutter membuat UUID v4 per payload draft ([uuid_generator.dart](../mobile/lib/core/utils/uuid_generator.dart)) sebagai header `Idempotency-Key` untuk mencegah booking ganda akibat retry/tap berulang.
   - Di backend, [BookingService.php](../backend/app/Services/BookingService.php) memproses pembuatan booking dalam `DB::transaction()` menggunakan hash SHA-256 idempotency, membuat kode unik `WSN-...`, menyalin snapshot nama paket, harga integer Rupiah, crew, dan fitur ke tabel `bookings`, serta mencatat log status awal `pending` di `booking_status_logs`.
   - Saat admin mengubah status ke `confirmed`, backend mengunci tanggal secara global (1 acara `confirmed` per tanggal kalender `Asia/Jakarta`) melalui `GET_LOCK`, `lockForUpdate`, dan kolom unik `confirmed_event_date` (menolak bentrok dengan `HTTP 409 Conflict`).
4. **Media Publik & Penyimpanan File:**
   - Foto paket diunggah admin via `multipart/form-data` (`POST` dengan `_method=PATCH` saat update) melalui validasi MIME & ukuran <= 5 MB di server ([AdminPackageService.php](../backend/app/Services/AdminPackageService.php)).
   - URL publik gambar diselesaikan dinamis melalui [PublicMediaUrl.php](../backend/app/Support/PublicMediaUrl.php) agar sesuai `APP_URL` produksi (`https://api.wasana.web.id/storage/...`) maupun origin dev lokal.

---

## 3. Pembagian Tanggung Jawab

| Lapisan | Tanggung Jawab |
|---|---|
| **Flutter Mobile (`mobile/`)** | Tampilan Material 3 dual-role (Customer & Admin), navigasi GoRouter + manajemen tombol kembali Android 16 ([shell_back_navigation_scope.dart](../mobile/lib/shared/widgets/shell_back_navigation_scope.dart)), validasi input awal UI, penyimpanan aman token, pembentukan UUID idempotency, peluncuran deep link WhatsApp manual (`https://wa.me/...`). |
| **Laravel REST API (`backend/`)** | Sumber kebenaran autentikasi Sanctum, verifikasi otorisasi role (`EnsureUserHasRole`), normalisasi nomor telepon (`628...`), validasi bisnis (`FormRequest`), perhitungan/snapshot harga dari DB (tidak menerima harga dari client), idempotency, aturan transisi status & log, penguncian konflik tanggal, serta agregasi statistik dashboard. |
| **MySQL / MariaDB** | Persistensi relasional ACID, constraint foreign key & unique (`booking_code`, `confirmed_event_date`, `(user_id, idempotency_key)`), indeks B-Tree, dan integritas snapshot historis. |

---

## 4. Strategi Autentikasi & Role

- **Token:** Laravel Sanctum Personal Access Token (`expires_at` dikonfigurasi dalam menit melalui `SANCTUM_TOKEN_EXPIRATION=43200` / 30 hari).
- **Registrasi Publik:** Hanya dapat membuat role `customer`; field `role` dilarang pada payload publik (`prohibited`).
- **Provisioning Admin:** Hanya melalui terminal server (`php artisan wasana:create-admin`) dengan input password tersembunyi (tanpa password default).
- **Penegakan Role & Isolasi Data:**
  - Role guard di Flutter (`AppRoutes.evaluateRedirect`) hanya mengatur UI/rute aplikasi.
  - Seluruh otorisasi riil dilakukan backend via middleware `auth:sanctum` dan `role:admin` / `role:customer`, pembatasan query `where('user_id', $user->id)` (`404` bila akses lintas customer), serta penyembunyian `internal_note` dari endpoint customer.

Lihat detail arsitektur spesifik per lapisan di [mobile-architecture.md](mobile-architecture.md), [database.md](database.md), [api.md](api.md), [authentication.md](authentication.md), dan [booking-workflow.md](booking-workflow.md).
