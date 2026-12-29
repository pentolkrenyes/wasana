# Mobile Admin Application — WASANA Mobile

Dokumen ini menjelaskan arsitektur modul, alur layar, integrasi API, keamanan role, serta fitur **Dashboard** dan **Profil Admin** pada **WASANA Mobile** (PHASE 9).

---

## 1. Daftar Layar Admin & Rute

| Layar | Rute | Akses | Endpoint API Terintegrasi |
|---|---|---|---|
| Dashboard Admin | `/admin/dashboard` | `admin` | `GET /api/v1/admin/dashboard` |
| Daftar Booking | `/admin/bookings` | `admin` | `GET /api/v1/admin/bookings` |
| Detail Booking | `/admin/bookings/:id` | `admin` | `GET /api/v1/admin/bookings/{id}`, `PATCH /api/v1/admin/bookings/{id}/status` |
| Daftar Paket | `/admin/packages` | `admin` | `GET /api/v1/admin/packages`, `DELETE /api/v1/admin/packages/{id}` |
| Tambah Paket | `/admin/packages/create` | `admin` | `POST /api/v1/admin/packages` |
| Detail Paket | `/admin/packages/:id` | `admin` | `GET /api/v1/admin/packages/{id}`, `DELETE /api/v1/admin/packages/{id}` |
| Edit Paket | `/admin/packages/:id/edit` | `admin` | `GET/PATCH/POST(_method=PATCH) /api/v1/admin/packages/{id}` |
| Daftar Klien | `/admin/clients` | `admin` | `GET /api/v1/admin/clients` |
| Detail Klien | `/admin/clients/:id` | `admin` | `GET /api/v1/admin/clients/{id}` |
| Profil Admin | `/admin/profile` | `admin` | `GET /api/v1/profile`, `POST /api/v1/logout` |
| Edit Profil Admin | `/admin/profile/edit` | `admin` | `PUT /api/v1/profile` |
| Ubah Password Admin | `/admin/profile/change-password` | `admin` | `POST /api/v1/change-password` |

---

## 2. Autentikasi & Keamanan Role Admin

- Admin masuk menggunakan halaman login yang sama dengan customer (`POST /api/v1/login`).
- Setelah login atau `restoreSession()`, profil diverifikasi dari `GET /api/v1/profile` melalui `authSessionProvider` terpusat (`FlutterSecureStorage` untuk token Sanctum).
- **Role Guard (`AppRoutes.evaluateRedirect`):**
  - Tamu (`unauthenticated`) yang mengakses `/admin/*` diarahkan ke `/login`.
  - Pengguna ber-role `customer` yang mencoba masuk ke rute `/admin/*` diarahkan kembali ke `/home`.
  - Pengguna ber-role `admin` yang mencoba rute di luar `/admin/*` diarahkan ke `/admin/dashboard`.
- **Pertahanan Lapis Backend:** Jika API mengembalikan `403`, layar menampilkan pesan *"Akses ditolak"*. Jika API mengembalikan `401`, interceptor membersihkan sesi lokal dan mengarahkan pengguna ke halaman login.

---

## 3. Dashboard Admin (`AdminDashboardScreen`)

- Mengambil seluruh metrik langsung dari `GET /api/v1/admin/dashboard` (tanpa angka statis/dummy dan tanpa angka pendapatan fiktif karena modul pembayaran tidak termasuk MVP).
- **11 Statistik Utama dari Database:**
  1. `total_clients` (Total Klien)
  2. `total_bookings` (Total Booking)
  3. `pending_bookings` (Menunggu Diproses)
  4. `contacted_bookings` (Sudah Dihubungi)
  5. `negotiation_bookings` (Konsultasi)
  6. `waiting_confirmation_bookings` (Menunggu Konfirmasi)
  7. `confirmed_bookings` (Dikonfirmasi)
  8. `completed_bookings` (Selesai)
  9. `cancelled_bookings` (Dibatalkan)
  10. `upcoming_events` (Acara Mendatang `confirmed >= hari ini Asia/Jakarta`)
  11. `active_packages` (Paket Aktif)
- **Bagian Tampilan:**
  - Header profil admin (`WasanaWordmark`, `ProfileAvatar`, sapaan nama admin, tanggal bisnis `Asia/Jakarta`).
  - Summary KPI Cards adaptif (grid 2 kolom di ponsel, 3 kolom di tablet).
  - Status Overview seluruh 7 status beserta rasio visual terhadap total booking.
  - Daftar **Booking Terbaru** (kode booking, nama pengantin, tanggal acara, paket snapshot, harga snapshot, status badge, ketuk untuk buka `/admin/bookings/:id`).
  - Daftar **Acara Mendatang** (nama pasangan, tanggal, jam acara, venue, paket, status badge, ketuk untuk buka `/admin/bookings/:id`).
- **UX:** Loading skeleton (`_DashboardSkeleton`), error state + tombol *Coba Lagi*, empty state, dan *pull-to-refresh* (`RefreshIndicator`).

---

## 4. Profil & Keamanan Admin (`AdminProfileScreen`)

- Menampilkan nama admin, badge **Role: Admin WASANA**, nomor WhatsApp, email, tanggal bergabung (`Asia/Jakarta`), dan ringkasan identitas bisnis WASANA.
- Terhubung langsung ke `/admin/profile/edit` (`EditProfileScreen` -> `PUT /api/v1/profile`) dan `/admin/profile/change-password` (`ChangePasswordScreen` -> `POST /api/v1/change-password`) dengan tema `WasanaTheme.adminTheme`.
- Tombol **Keluar Akun Admin** menampilkan dialog konfirmasi sebelum memanggil `POST /api/v1/logout`, menghapus token dari `FlutterSecureStorage`, dan mengarahkan ke `/welcome`.
