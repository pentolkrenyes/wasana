# Mobile Navigation & Routing — WASANA Mobile

Dokumen ini menjelaskan struktur rute GoRouter, aturan navigasi adaptif Customer & Admin, serta mekanisme role guard pada **WASANA Mobile**.

---

## 1. Daftar Rute Terpusat (`AppRoutes` & `RouteNames`)

### Rute Publik
| Path | Nama (`RouteNames`) | Keterangan |
|---|---|---|
| `/splash` | `splash` | Splash screen fade-in + `restoreSession()` sebelum redirect |
| `/welcome` | `welcome` | Gerbang pembuka untuk tamu sebelum eksplorasi layanan/login |
| `/login` | `login` | Halaman masuk akun Customer & Admin (`POST /api/v1/login`) |
| `/register` | `register` | Halaman pendaftaran Customer (`POST /api/v1/register`) |
| `/home` | `home` | Tab 0 CustomerShell (Beranda publik & layanan) |
| `/packages` | `packages` | Tab 1 CustomerShell (Daftar paket aktif) |
| `/packages/:id` | `packageDetail` | Detail paket di atas shell (`rootNavigatorKey`) |
| `/gallery` | `gallery` | Grid galeri filter kategori, pagination, & lightbox |
| `/contact` | `contact` | Informasi kontak & WhatsApp resmi WASANA |

### Rute Customer (`role: customer`)
| Path | Nama (`RouteNames`) | Keterangan |
|---|---|---|
| `/bookings/create` | `bookingCreate` | Formulir pengajuan booking (`?packageId=...`) |
| `/bookings/summary` | `bookingSummary` | Ringkasan & dialog konfirmasi pengiriman booking |
| `/bookings/success` | `bookingSuccess` | Konfirmasi kode booking `WSN-...` & WhatsApp admin |
| `/my-bookings` | `myBookings` | Tab 2 CustomerShell (Daftar booking milik sendiri) |
| `/my-bookings/:id` | `myBookingDetail` | Detail booking & timeline status customer (`rootNavigatorKey`) |
| `/profile` | `profile` | Tab 3 CustomerShell (Profil & logout) |
| `/profile/edit` | `profileEdit` | Form edit nama, nomor WhatsApp, & email (`PUT /api/v1/profile`) |
| `/profile/change-password` | `changePassword` | Form ganti password (`POST /api/v1/change-password`) |

### Rute Admin (`role: admin`)
| Path | Nama (`RouteNames`) | Keterangan |
|---|---|---|
| `/admin/dashboard` | `adminDashboard` | Tab 0 AdminShell (Dashboard ringkasan 11 statistik & event) |
| `/admin/bookings` | `adminBookings` | Tab 1 AdminShell (Daftar, cari, filter, & pagination booking) |
| `/admin/bookings/:id` | `adminBookingDetail` | Detail booking, snapshot, catatan internal, ubah status (`rootNavigatorKey`) |
| `/admin/packages` | `adminPackages` | Tab 2 AdminShell (Daftar, filter aktif, & arsip paket) |
| `/admin/packages/create` | `adminPackageCreate` | Form tambah paket + fasilitas + upload foto (`rootNavigatorKey`, di atas `:id`) |
| `/admin/packages/:id` | `adminPackageDetail` | Detail paket, seluruh fasilitas terurut, & konfirmasi arsip (`rootNavigatorKey`) |
| `/admin/packages/:id/edit` | `adminPackageEdit` | Form edit paket, reorder fasilitas, & ganti foto (`rootNavigatorKey`) |
| `/admin/clients` | `adminClients` | Tab 3 AdminShell (Daftar klien read-only, cari, & filter registrasi) |
| `/admin/clients/:id` | `adminClientDetail` | Detail klien, ringkasan status, & riwayat booking (`rootNavigatorKey`) |
| `/admin/profile` | `adminProfile` | Tab 4 AdminShell (Profil admin, role badge, & logout) |
| `/admin/profile/edit` | `adminProfileEdit` | Form edit profil admin (`EditProfileScreen`, `rootNavigatorKey`) |
| `/admin/profile/change-password` | `adminChangePassword` | Form ganti password admin (`ChangePasswordScreen`, `rootNavigatorKey`) |

---

## 2. Navigation Shell & Responsivitas

### CustomerShell (`lib/features/customer/shell/customer_shell.dart`)
- Menggunakan `StatefulShellRoute.indexedStack` dengan 4 menu: **Beranda**, **Paket**, **Booking Saya**, **Profil**.
- **Smartphone (`width < 720px`):** `NavigationBar` di dalam `SafeArea(top: false)` dengan aksen aktif champagne gold.
- **Tablet / Layar Lebar (`width >= 720px`):** `NavigationRail` di sisi kiri layar agar tata letak proporsional.

### AdminShell (`lib/features/admin/shell/admin_shell.dart`)
- Menggunakan `StatefulShellRoute.indexedStack` dengan 5 menu: **Dashboard**, **Booking**, **Paket**, **Klien**, **Profil** dan otomatis menerapkan `WasanaTheme.adminTheme`.
- **Smartphone (`width < 720px`):** `NavigationBar` responsif di bagian bawah layar.
- **Tablet / Layar Lebar (`width >= 720px`):** `NavigationRail` sidebar dengan wordmark WASANA pada sisi kiri layar.

---

## 3. Struktur Route Guard (`AppRoutes.evaluateRedirect`)

1. **`/splash`:** Selalu diizinkan selama proses inisialisasi agar animasi splash dan pemulihan sesi berjalan utuh.
2. **`AuthStatus.initializing`:** Seluruh rute selain `/splash` diarahkan ke `/splash`.
3. **`AuthStatus.unauthenticated` (Tamu):**
   - Rute `/welcome`, `/login`, `/register`, `/home`, `/packages`, `/packages/:id`, `/gallery`, `/contact` diizinkan.
   - Akses ke `/bookings/*`, `/my-bookings*`, `/profile*`, atau `/admin/*` diarahkan ke `/login`.
4. **`role == customer`:**
   - Akses ke `/admin/*`, `/welcome`, `/login`, atau `/register` diarahkan ke `/home`.
5. **`role == admin`:**
   - Akses ke rute selain `/admin/*` diarahkan ke `/admin/dashboard`.

Perubahan status/role pada `authSessionProvider` memicu `RouterRefreshNotifier` (`GoRouter.refreshListenable`) sehingga navigasi berpindah otomatis setelah login, registrasi, atau logout / `401` (sedangkan pembaruan nama profil tidak mengganggu stack navigasi).
