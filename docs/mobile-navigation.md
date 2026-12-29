# Mobile Navigation & Routing — WASANA Mobile

Dokumen ini menjelaskan struktur rute GoRouter, aturan navigasi adaptif Customer & Admin, serta mekanisme role guard pada **WASANA Mobile**.

---

## 1. Daftar Rute Terpusat (`AppRoutes` & `RouteNames`)

### Rute Publik
| Path | Nama (`RouteNames`) | Keterangan |
|---|---|---|
| `/splash` | `splash` | Splash screen fade-in + `restoreSession()` sebelum redirect |
| `/welcome` | `welcome` | Gerbang pembuka untuk tamu sebelum eksplorasi layanan/login |
| `/home` | `home` | Tab 0 CustomerShell (Beranda publik & layanan) |
| `/packages` | `packages` | Tab 1 CustomerShell (Daftar paket aktif) |
| `/packages/:id` | `packageDetail` | Detail paket di atas shell (`_rootNavigatorKey`) |
| `/contact` | `contact` | Informasi kontak & WhatsApp resmi WASANA |

### Rute Customer (`role: customer`)
| Path | Nama (`RouteNames`) | Keterangan |
|---|---|---|
| `/my-bookings` | `myBookings` | Tab 2 CustomerShell (Daftar booking milik sendiri) |
| `/my-bookings/:id` | `myBookingDetail` | Detail booking customer (`_rootNavigatorKey`) |
| `/profile` | `profile` | Tab 3 CustomerShell (Profil & manajemen akun) |

### Rute Admin (`role: admin`)
| Path | Nama (`RouteNames`) | Keterangan |
|---|---|---|
| `/admin/dashboard` | `adminDashboard` | Tab 0 AdminShell (Dashboard ringkasan) |
| `/admin/bookings` | `adminBookings` | Tab 1 AdminShell (Daftar & pengelolaan booking) |
| `/admin/packages` | `adminPackages` | Tab 2 AdminShell (CRUD & arsip paket) |
| `/admin/clients` | `adminClients` | Tab 3 AdminShell (Daftar & riwayat klien) |
| `/admin/profile` | `adminProfile` | Tab 4 AdminShell (Profil & keamanan akun admin) |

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
   - Rute `/welcome`, `/home`, `/packages`, `/packages/:id`, `/contact` diizinkan.
   - Akses ke `/my-bookings*`, `/profile`, atau `/admin/*` diarahkan kembali ke `/welcome`.
4. **`role == customer`:**
   - Akses ke `/admin/*` atau `/welcome` diarahkan ke `/home`.
5. **`role == admin`:**
   - Akses ke rute selain `/admin/*` diarahkan ke `/admin/dashboard`.

Perubahan pada `authSessionProvider` otomatis memicu `RouterRefreshNotifier` (`GoRouter.refreshListenable`) sehingga navigasi berpindah seketika setelah login, registrasi, atau logout / `401` pada PHASE 8–9.
