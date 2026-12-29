# Laporan Security Review & Hardening — WASANA Mobile & Backend

Tanggal evaluasi: `2026-12-29` (`Asia/Jakarta`)
Fase: **PHASE 11 — Security, Performance, dan Production Readiness**
Baseline audit: Checkpoint `phase-10-complete` (`a5d8ef5d33d8986ffa1974dc527f872809b8755d`)

---

## 1. Ringkasan Eksekutif

Audit menyeluruh dilakukan terhadap autentikasi Sanctum, otorisasi role, isolasi data customer (IDOR), rate limiting, validasi input, keamanan query SQL, keamanan upload file multipart, manajemen secret & `.env`, konfigurasi CORS, keamanan jaringan Android/iOS, penanganan error production, dan strategi backup MySQL.

Seluruh kontrol inti dari PHASE 1–10 terbukti kuat, dan ditemukan **empat celah kesiapan production** yang langsung diperbaiki beserta penambahan regression tests otomatis:

1. **Penambahan konfigurasi CORS eksplisit ([backend/config/cors.php](../backend/config/cors.php))**: menggantikan default wildcard framework Laravel dengan whitelist origin berbasis `CORS_ALLOWED_ORIGINS` (default `[]` pada `APP_ENV=production`), metode HTTP terdefinisi, dan whitelist header (`Accept`, `Authorization`, `Content-Type`, `Idempotency-Key`, `Origin`, `X-Requested-With`).
2. **Proteksi path traversal string `image` ([BasePackageRequest.php](../backend/app/Http/Requests/Api/V1/Admin/BasePackageRequest.php) & [AdminPackageService.php](../backend/app/Services/AdminPackageService.php))**: menolak string `..`, `\`, control character, `javascript:`, `data:`, atau `file://` di request JSON maupun di helper penghapusan file lokal.
3. **Sanitasi pesan HTTP exception non-debug ([backend/bootstrap/app.php](../backend/bootstrap/app.php))**: menstandarkan pesan `400`, `403`, `404`, `405`, `413`, `419`, `429`, `503` ke Bahasa Indonesia dan mencegah pesan exception internal bocor saat `APP_DEBUG=false`.
4. **Penegakan protokol `https://` pada konfigurasi production Flutter ([app_config.dart](../mobile/lib/core/config/app_config.dart))**: `AppConfig.resolveBaseUrl()` menolak `API_BASE_URL` selain HTTPS saat `APP_ENV=production`.

---

## 2. Matriks Hasil Audit Keamanan Backend & Mobile

| Domain | Ruang Lingkup yang Diaudit | Temuan & Status | Bukti / Lokasi |
|---|---|---|---|
| **Autentikasi Sanctum** | Register, login multi-identifier, token expiration (`SANCTUM_TOKEN_EXPIRATION` satuan menit: `43200` = 30 hari / contoh `720` = 12 jam, fallback aman bila kosong), logout revoke token, `changePassword` cabut token lain, cron `sanctum:prune-expired` | **AMAN (DIPERKUAT PHASE 11)** | [AuthController.php](../backend/app/Http/Controllers/Api/V1/AuthController.php), [AuthService.php](../backend/app/Services/AuthService.php), [sanctum.php](../backend/config/sanctum.php) |
| **Otorisasi & Role Boundary** | Middleware `role:admin` & `role:customer`, `prohibited` pada field `role` di register/profile | **AMAN** | [EnsureUserHasRole.php](../backend/app/Http/Middleware/EnsureUserHasRole.php), [RegisterRequest.php](../backend/app/Http/Requests/Api/V1/Auth/RegisterRequest.php), [UpdateProfileRequest.php](../backend/app/Http/Requests/Api/V1/Auth/UpdateProfileRequest.php) |
| **Isolasi Data Customer (IDOR)** | `GET /my-bookings` & `GET /my-bookings/{id}` scope `user_id` (`404` bila bukan milik sendiri), `internal_note` disembunyikan via `CustomerBookingResource`, data klien admin read-only & hanya `role = customer` | **AMAN** | [CustomerBookingController.php](../backend/app/Http/Controllers/Api/V1/CustomerBookingController.php), [CustomerBookingResource.php](../backend/app/Http/Resources/CustomerBookingResource.php), [AdminClientService.php](../backend/app/Services/AdminClientService.php) |
| **Anti-Tampering & Double Booking** | Larangan mengirim `booking_code`, `status`, `price`, `package_*_snapshot`, `user_id`, `internal_note`, `confirmed_event_date` di booking; `DB::transaction`, `GET_LOCK`, ordered `lockForUpdate`, constraint unik `confirmed_event_date`, idempotency SHA-256 | **AMAN** | [StoreBookingRequest.php](../backend/app/Http/Requests/Api/V1/Booking/StoreBookingRequest.php), [BookingService.php](../backend/app/Services/BookingService.php) |
| **Rate Limiting** | `login` (`5/mnt` per identifier ternormalisasi+IP & `20/mnt` per IP), `register` (`5/mnt` per IP), `change-password` (`5/mnt` per user/IP) | **AMAN** | [AppServiceProvider.php](../backend/app/Providers/AppServiceProvider.php), [api.php](../backend/routes/api.php) |
| **SQL Injection & Filter Search** | Seluruh query search/filter memakai Eloquent parameter binding (`LIKE ?` / `= ?`) serta escape karakter `\`, `%`, `_`; tidak ada interpolasi variabel ke SQL mentah | **AMAN** | [AdminBookingController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminBookingController.php), [AdminPackageController.php](../backend/app/Http/Controllers/Api/V1/Admin/AdminPackageController.php), [AdminClientService.php](../backend/app/Services/AdminClientService.php) |
| **Upload Gambar & File Security** | Validasi multipart (`image`, `mimes:jpeg,jpg,png,webp`, `mimetypes:image/jpeg,image/png,image/webp`, `max:5120`), nama hash acak Laravel di disk `public/packages`, + hardening anti path traversal (`..`, `\`, scheme berbahaya) | **DIPERKUAT (PHASE 11)** | [BasePackageRequest.php](../backend/app/Http/Requests/Api/V1/Admin/BasePackageRequest.php), [AdminPackageService.php](../backend/app/Services/AdminPackageService.php) |
| **CORS & HTTP Exceptions** | Konfigurasi `config/cors.php` membaca daftar origin terpisah koma `CORS_ALLOWED_ORIGINS` (default `[]` pada `APP_ENV=production`), `HandleCors` preflight whitelist/blokir, `LOG_DAILY_DAYS=30` di `.env.production.example`, serta sanitasi pesan HTTP exception & `APP_DEBUG=false` `500` handler | **DIPERKUAT (PHASE 11)** | [cors.php](../backend/config/cors.php), [logging.php](../backend/config/logging.php), [bootstrap/app.php](../backend/bootstrap/app.php) |
| **Secret & Environment Separation** | Pemindaian codebase bebas password/token hardcoded; `.env` & `.env.production` tetap di-ignore `.gitignore`; template production tersedia terpisah tanpa secret | **AMAN & LENGKAP** | [.gitignore](../.gitignore), [backend/.env.example](../backend/.env.example), [backend/.env.production.example](../backend/.env.production.example), [CreateAdminCommand.php](../backend/app/Console/Commands/CreateAdminCommand.php) |
| **Keamanan Mobile Flutter** | Token Sanctum disimpan di `FlutterSecureStorage` (bukan `SharedPreferences`), `badCertificateCallback` tidak digunakan, `usesCleartextTraffic` hanya di manifest `debug`/`profile`, ATS default iOS aktif di `Info.plist`, logging nonaktif di release/production, serta validasi `https://` pada mode production | **DIPERKUAT (PHASE 11)** | [secure_storage_service.dart](../mobile/lib/core/storage/secure_storage_service.dart), [api_interceptors.dart](../mobile/lib/core/network/api_interceptors.dart), [app_config.dart](../mobile/lib/core/config/app_config.dart), [AndroidManifest.xml](../mobile/android/app/src/main/AndroidManifest.xml), [Info.plist](../mobile/ios/Runner/Info.plist) |

---

## 3. Verifikasi Automated Security & Regression Tests

Seluruh skenario keamanan berikut telah diuji otomatis dalam [SecurityAndProductionReadinessTest.php](../backend/tests/Feature/SecurityAndProductionReadinessTest.php) dan [app_config_and_network_test.dart](../mobile/test/core/config/app_config_and_network_test.dart):

- Isolasi data customer lintas akun (`404` pada booking milik customer lain, nol kebocoran `internal_note`/`idempotency_key`, `403` untuk akses admin dari customer, `401` untuk guest).
- Rate limiting HTTP `429` pada endpoint `login` dan `register`.
- Ketahanan endpoint pencarian/filter (`admin/bookings`, `admin/clients`, `admin/packages`, `gallery`) terhadap payload SQL injection.
- Penolakan upload file `.php` tersamarkan, gambar > `5 MB`, dan payload string path traversal (`../../.env`, `..\\..\\secret.txt`, `javascript:...`), serta verifikasi nama hash tersimpan di `packages/`.
- Penyembunyian stack trace & path internal pada `500` saat `APP_DEBUG=false`, evaluasi isolasi env (`CORS_ALLOWED_ORIGINS` terpisah koma, `SANCTUM_TOKEN_EXPIRATION=43200`/`720` menit + fallback aman, `LOG_DAILY_DAYS=30` vs default `14`), serta preflight runtime `HandleCors` di [cors.php](../backend/config/cors.php).
- Penegakan protokol `https://` oleh `AppConfig.resolveBaseUrl()` pada `AppEnvironment.production`.

Hasil eksekusi test terbaru:
- **Backend SQLite (`php artisan test`):** `51 tests, 51 passed (585 assertions), 4483ms` (`PASS`)
- **Backend MySQL `wasana_test` (`php artisan test`):** `51 tests, 51 passed (585 assertions), 14138ms` (`PASS`)
- **Laravel Pint (`php vendor/bin/pint --test`):** `passed` (`PASS`)
- **Flutter Format Check (`dart format --output=none --set-exit-if-changed lib test integration_test`):** `119 files (0 changed)`, exit code `0` (`PASS`; catatan `dart format .` pada Windows gagal traverse path >260 karakter di folder artefak `build/` setelah build APK, exit code `1`)
- **Flutter Analyze & Test (`flutter analyze`, `flutter test`):** `No issues found!` (exit code `0`), `58/58 tests passed` (exit code `0`) (`PASS`)
- **Flutter Debug APK (`flutter build apk --debug`):** `assembleDebug` berhasil (`74.1s`), exit code `0` (`PASS`)
- **Live Hosting HTTPS / Release Signing / iOS Build:** Menunggu **PHASE 12–14** (`PARTIAL/PENDING` sesuai ruang lingkup PHASE 11)
