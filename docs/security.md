# Security Guidelines & Verification — WASANA Mobile

Dokumen ini mencatat kontrol keamanan yang telah diterapkan pada backend WASANA Mobile (hingga **PHASE 3**).

---

## 1. Kontrol Keamanan Terimplementasi

| Area | Implementasi | Lokasi |
|---|---|---|
| **Hashing Password** | Cast `'password' => 'hashed'` menggunakan bcrypt (`BCRYPT_ROUNDS=12` pada `.env`) | [User.php](../backend/app/Models/User.php) |
| **Kebijakan Password** | Minimal 8 karakter, kombinasi huruf & angka (`Password::min(8)->letters()->numbers()`) + konfirmasi | [RegisterRequest.php](../backend/app/Http/Requests/Api/V1/Auth/RegisterRequest.php), [ChangePasswordRequest.php](../backend/app/Http/Requests/Api/V1/Auth/ChangePasswordRequest.php) |
| **Token Autentikasi** | Laravel Sanctum Personal Access Token (hash SHA-256 di DB, expiration 30 hari default, revocable) | [sanctum.php](../backend/config/sanctum.php), [AuthService.php](../backend/app/Services/AuthService.php) |
| **Anti Privilege Escalation** | `role` dipaksa `customer` di server saat registrasi; atribut `role` ditolak (`prohibited`) pada `RegisterRequest` dan `UpdateProfileRequest`; `AuthService` tidak pernah memakai `$request->all()` | [AuthService.php](../backend/app/Services/AuthService.php), [RegisterRequest.php](../backend/app/Http/Requests/Api/V1/Auth/RegisterRequest.php), [UpdateProfileRequest.php](../backend/app/Http/Requests/Api/V1/Auth/UpdateProfileRequest.php) |
| **Role Enforcement** | Middleware `EnsureUserHasRole` (`role:admin`, `role:customer`) menegakkan batas akses di backend (`401` / `403`) | [EnsureUserHasRole.php](../backend/app/Http/Middleware/EnsureUserHasRole.php), [api.php](../backend/routes/api.php) |
| **Anti User Enumeration** | Login salah password dan identifier tidak ditemukan mengembalikan respons `401` identik | [AuthController.php](../backend/app/Http/Controllers/Api/V1/AuthController.php) |
| **Rate Limiting** | `login`: 5/menit per identifier ternormalisasi+IP & 20/menit per IP; `register`: 5/menit per IP; `change-password`: 5/menit per user | [AppServiceProvider.php](../backend/app/Providers/AppServiceProvider.php) |
| **Proteksi Data Sensitif** | `#[Hidden(['password', 'remember_token'])]` pada `User` dan serialisasi eksplisit via `UserResource` | [User.php](../backend/app/Models/User.php), [UserResource.php](../backend/app/Http/Resources/UserResource.php) |
| **Penanganan Error Production** | Saat `APP_DEBUG=false`, seluruh exception pada `api/*` dikembalikan sebagai JSON standar tanpa stack trace | [bootstrap/app.php](../backend/bootstrap/app.php) |
| **Keamanan Credential Repo** | `.env`, signing key, dan secret diabaikan oleh `.gitignore`; tidak ada password admin default | [.gitignore](../.gitignore), [AdminSeeder.php](../backend/database/seeders/AdminSeeder.php) |
| **Integritas SQL & Histori** | Query melalui Eloquent ORM/query binding; relasi `bookings` dan `booking_status_logs` memakai `RESTRICT ON DELETE` | [create_bookings_table.php](../backend/database/migrations/2026_12_29_000003_create_bookings_table.php) |
| **Proteksi Booking & Isolasi Customer** | `StoreBookingRequest` melarang manipulasi `booking_code`, `status`, `price`, `user_id`, `internal_note`; `GET /my-bookings/{id}` mengembalikan `404` untuk booking milik akun lain; `CustomerBookingResource` menyembunyikan `internal_note` | [StoreBookingRequest.php](../backend/app/Http/Requests/Api/V1/Booking/StoreBookingRequest.php), [CustomerBookingResource.php](../backend/app/Http/Resources/CustomerBookingResource.php) |
| **Anti Double Booking & Idempotency** | `BookingService` menggunakan `DB::transaction()`, MySQL `GET_LOCK`, ordered `lockForUpdate()`, constraint unik `confirmed_event_date`, serta SHA-256 `idempotency_hash` | [BookingService.php](../backend/app/Services/BookingService.php) |
| **Proteksi Upload & Arsip Paket** | Validasi file multipart (`JPEG`/`PNG`/`WebP`, MIME type check, maks `5 MB`); penghapusan gambar lama hanya setelah transaksi commit sukses; paket diarsip via `is_active = false` + `SoftDeletes` (tanpa `forceDelete`) | [BasePackageRequest.php](../backend/app/Http/Requests/Api/V1/Admin/BasePackageRequest.php), [AdminPackageService.php](../backend/app/Services/AdminPackageService.php) |
| **Privasi Data Klien & Dashboard** | Daftar/detail klien hanya memfilter `role = customer`, bersifat read-only, tidak pernah menampilkan `password`, `remember_token`, atau token akses; dashboard admin tidak memunculkan data sensitif atau angka keuangan fiktif | [AdminClientService.php](../backend/app/Services/AdminClientService.php), [AdminDashboardResource.php](../backend/app/Http/Resources/AdminDashboardResource.php) |

---

## 2. Pengingat Operasional Production

- Pastikan `APP_ENV=production` dan `APP_DEBUG=false` pada server production.
- Sajikan seluruh endpoint `/api/v1/*` hanya melalui HTTPS dan atur `CORS` sesuai kebutuhan.
- Jangan menaruh file `.env`, backup SQL, atau file log di direktori web publik.
- Jangan menjalankan `php artisan migrate:fresh` pada database production atau development yang berisi data penting.
