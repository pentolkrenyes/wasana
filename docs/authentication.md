# Authentication & Role Authorization — WASANA Mobile

Dokumen ini menjelaskan mekanisme autentikasi API mobile berbasis **Laravel Sanctum** serta penegakan otorisasi role `admin` dan `customer` pada backend WASANA.

---

## 1. Arsitektur Token (Laravel Sanctum)

- **Package:** `laravel/sanctum` (`v4.5.0`) dengan trait `HasApiTokens` pada [User.php](../backend/app/Models/User.php).
- **Penyimpanan Token:** Tabel `personal_access_tokens` menyimpan hash SHA-256 dari token; plain-text token hanya dikembalikan satu kali pada respons `register` atau `login`.
- **Masa Berlaku Token:** Dikonfigurasi pada [sanctum.php](../backend/config/sanctum.php) melalui `SANCTUM_TOKEN_EXPIRATION` dengan default `43200` menit (30 hari). Timestamp kedaluwarsa (`expires_at`, format ISO-8601 `Asia/Jakarta`) disertakan dalam respons auth.
- **Pencabutan Token (Revocation):**
  - `POST /api/v1/logout` mencabut token Sanctum yang sedang dipakai (`currentAccessToken()->delete()`).
  - `POST /api/v1/logout-all` mencabut seluruh token milik pengguna.
  - `POST /api/v1/change-password` (dan alias `PUT /api/v1/profile/password`) otomatis mencabut semua token milik perangkat/sesi lain setelah password diganti.

---

## 2. Alur Registrasi Customer

1. Client mengirim `POST /api/v1/register` dengan `name`, `phone`, `email` (opsional), `password`, `password_confirmation`, dan opsional `device_name`.
2. [RegisterRequest.php](../backend/app/Http/Requests/Api/V1/Auth/RegisterRequest.php) menormalisasi `phone` via `PhoneNormalizer` ke digit `628...` dan menormalkan `email` ke huruf kecil sebelum pengecekan aturan `unique` pada tabel `users`.
3. Input `role` ditolak secara eksplisit (`prohibited` -> `422`), dan [AuthService.php](../backend/app/Services/AuthService.php) selalu menetapkan `'role' => UserRole::Customer` di sisi server.
4. Setelah akun tersimpan di dalam database transaction, Sanctum menerbitkan Personal Access Token awal.

---

## 3. Alur Login Multi-Identifier

1. Endpoint `POST /api/v1/login` menerima `identifier` (email atau nomor WhatsApp dalam berbagai format seperti `08...`, `+628...`, atau `628...`) dan `password`.
2. `AuthService::findByIdentifier()` mengenali email yang valid secara case-insensitive atau menormalisasi nomor WhatsApp melalui `PhoneNormalizer::tryNormalize()`.
3. Jika akun tidak ditemukan atau `Hash::check()` gagal, API selalu mengembalikan `401 Unauthorized` dengan pesan generik (`Email/WhatsApp atau password tidak valid`) tanpa membocorkan apakah akun terdaftar.
4. Rate limiting `throttle:login` membatasi maksimal **5 percobaan per menit per kombinasi identifier ternormalisasi + IP** dan **20 percobaan per menit per IP**.

---

## 4. Role Authorization (`admin` & `customer`)

- Role didefinisikan pada enum [UserRole.php](../backend/app/Enums/UserRole.php): `admin` dan `customer`.
- Middleware [EnsureUserHasRole.php](../backend/app/Http/Middleware/EnsureUserHasRole.php) didaftarkan pada [bootstrap/app.php](../backend/bootstrap/app.php) dengan alias `role`:
  - Tanpa token valid -> `401 Silakan login terlebih dahulu`.
  - Role pengguna tidak termasuk parameter middleware (mis. `customer` mengakses rute `role:admin`) -> `403 Anda tidak memiliki izin untuk mengakses resource ini`.
- Pengguna tidak dapat mengubah rolenya sendiri melalui `PUT /api/v1/profile` ([UpdateProfileRequest.php](../backend/app/Http/Requests/Api/V1/Auth/UpdateProfileRequest.php) menolak `role` dan hanya memperbarui `name`, `phone`, `email`).

---

## 5. Provisioning Akun Admin Aman

Akun admin **tidak pernah** dapat dibuat melalui endpoint publik dan tidak menggunakan password default di repository.

Cara pembuatan admin:
1. **Terminal interaktif (direkomendasikan):**
   ```bash
   cd backend
   php artisan wasana:create-admin
   ```
   Command [CreateAdminCommand.php](../backend/app/Console/Commands/CreateAdminCommand.php) menormalkan nomor WhatsApp, memvalidasi duplikasi email/telepon, meminta password tersembunyi (`secret()`) beserta konfirmasi minimal 8 karakter, lalu menyimpan akun dengan `role = admin`.
2. **Melalui environment variable (opsional untuk deployment terotomasi):**
   Set `ADMIN_SEED_PHONE`, `ADMIN_SEED_PASSWORD` (dan opsional `ADMIN_SEED_NAME`, `ADMIN_SEED_EMAIL`) pada environment server yang aman lalu jalankan `AdminSeeder`. Tanpa variabel ini, `AdminSeeder` otomatis dilewati.

---

## 6. Kontrak Keamanan Klien Mobile (Flutter)

- Token harus disimpan hanya di `FlutterSecureStorage` (bukan `SharedPreferences` atau log console).
- Jika API mengembalikan `401 Unauthorized`, aplikasi wajib menghapus token lokal dan mengarahkan pengguna kembali ke halaman login.
- Role pada respons login/profil digunakan hanya untuk pengalihan navigasi UI; seluruh penegakan otorisasi tetap berada di backend Laravel.
