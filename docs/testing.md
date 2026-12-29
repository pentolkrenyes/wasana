# Panduan Testing — WASANA Mobile & Backend

Dokumen ini merangkum cara menjalankan seluruh suite pengujian pada backend Laravel dan aplikasi mobile Flutter WASANA.

---

## 1. Pengujian Backend (`backend/`)

- **Code Formatting (Laravel Pint):**
  ```bash
  cd backend
  ./vendor/bin/pint --test
  ```
- **Feature & Unit Tests (SQLite in-memory):**
  ```bash
  cd backend
  php artisan test
  ```
- **Feature & Unit Tests (MySQL `wasana_test`):**
  Pastikan Laragon MySQL aktif dan database `wasana_test` tersedia (jangan jalankan test terhadap database development `wasana`):
  ```powershell
  cd backend
  $env:DB_CONNECTION="mysql"
  $env:DB_HOST="127.0.0.1"
  $env:DB_PORT="3306"
  $env:DB_DATABASE="wasana_test"
  $env:DB_USERNAME="root"
  $env:DB_PASSWORD=""
  php artisan test
  ```

---

## 2. Pengujian Aplikasi Mobile Flutter (`mobile/`)

- **Format & Static Analysis:**
  ```bash
  cd mobile
  dart format .
  flutter analyze
  ```
- **Seluruh Unit, Repository, Provider, & Widget Tests:**
  ```bash
  cd mobile
  flutter test
  ```
  Cakupan suite test mobile saat ini (**56 tests**):
  - `test/core/utils/formatters_test.dart` — Rupiah formatter, tanggal Indonesia `Asia/Jakarta`, normalisasi WA, UUID v4, dan URI WhatsApp.
  - `test/core/config/app_config_and_network_test.dart` — Resolver `API_BASE_URL`, `SecureStorageService`, interceptor token/401, `ApiErrorMapper`, DTO parsing.
  - `test/core/routing/app_routes_guard_test.dart` — Role-based redirect guard untuk tamu, customer, dan admin.
  - `test/core/widgets/design_system_widgets_test.dart` — Theme dual-role, komponen reusable, responsivitas `320px`.
  - `test/features/auth/auth_repository_and_screens_test.dart` — Login, register, verifikasi sesi `/profile`, edit profil, logout, dan redirect role.
  - `test/features/customer/home_packages_gallery_test.dart` — Integrasi API publik Beranda, Paket, Detail Paket (`404`/nonaktif), Galeri (filter kategori, pagination, placeholder).
  - `test/features/customer/booking_flow_and_history_test.dart` — Alur form booking, idempotency retry & UUID baru, anti-double-submit, penanganan `409`/`422`, layar sukses, filter status `Booking Saya`, detail timeline, privasi `internal_note`.
  - `test/features/admin/admin_dashboard_and_auth_test.dart` — Guard rute sub-admin, `401` cleanup + redirect ke login, parsing & tampilan 11 KPI dashboard, error `500`/retry, `403` access denied, tanpa angka pendapatan fiktif, responsivitas `320px`.
  - `test/features/admin/admin_bookings_test.dart` — Aturan transisi status backend, daftar booking + debounce search + filter status + pagination, detail booking (snapshot harga/crew/fasilitas + `internal_note`), tombol WhatsApp manual, konfirmasi status + penolakan `409 Conflict` & alasan pembatalan wajib dari `confirmed`.
  - `test/features/admin/admin_packages_test.dart` — Validator foto `JPEG`/`PNG`/`WebP` `<= 5 MB`, daftar & filter aktif paket, arsip aman via dialog konfirmasi, form tambah/edit paket dengan integer Rupiah, dynamic reorderable features, upload `multipart/form-data` (`POST` + `_method=PATCH` pada edit), penanganan error `422` tanpa kehilangan gambar.
  - `test/features/admin/admin_clients_and_profile_test.dart` — Daftar & detail klien read-only (pencarian, pagination, status summary, riwayat booking klik -> detail booking, WhatsApp launcher), `AdminProfileScreen`, edit profil, ubah password, & konfirmasi logout + pembersihan secure storage.
  - `test/widget_test.dart` — Splash screen, Welcome, `CustomerShell` 4 menu, real `AdminShell` 5 menu & responsivitas tablet.

---

## 3. Pengujian Manual pada Android Emulator / Perangkat Fisik

> **Catatan Jadwal (PHASE 8 & PHASE 9):** Manual live E2E testing menggunakan perangkat atau emulator Android terhadap server Laravel masih tertunda dan dijadwalkan untuk diverifikasi pada **PHASE 10** (seluruh 56 test terautomasi pada PHASE 8 & PHASE 9 lulus dengan adapter HTTP mock).

1. Jalankan backend Laravel agar menerima koneksi dari jaringan lokal / emulator:
   ```bash
   cd backend
   php artisan serve --host=0.0.0.0 --port=8000
   ```
2. Jalankan Flutter sesuai target perangkat:
   - **Android Emulator:**
     ```bash
     cd mobile
     flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
     ```
   - **Perangkat Android Fisik (dalam Wi-Fi / LAN yang sama dengan PC):**
     Cari IP LAN komputer (mis. `192.168.1.10`) lalu jalankan:
     ```bash
     cd mobile
     flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
     ```
3. **Skenario Pengujian Manual yang Disarankan:**
   - Buka tanpa login -> cek Beranda, Paket (Aruna/Maheswara/Paramita), Detail Paket, dan Galeri.
   - Daftar akun baru / login customer -> cek pengisian otomatis nomor WhatsApp di form booking.
   - Ajukan booking baru -> tinjau ringkasan -> konfirmasi dialog -> pastikan kode `WSN-...` muncul dan status awal `Menunggu Diproses`.
   - Buka **Booking Saya** -> buka detail booking -> cek timeline status dan tombol WhatsApp.
   - Uji **Edit Profil**, **Ubah Password**, dan **Keluar Akun**.
   - Masuk sebagai akun **Admin**: verifikasi statistik & event pada Dashboard -> ubah status booking (termasuk uji konflik `409` pada tanggal terkonfirmasi) -> tambah/edit paket, atur urutan fasilitas, unggah foto `<= 5 MB`, dan arsipkan paket -> cek detail klien read-only dan riwayat booking -> uji edit profil, ubah password, dan logout admin.
