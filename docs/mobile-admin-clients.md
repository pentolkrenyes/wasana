# Manajemen Data Klien Admin (Read-Only) — WASANA Mobile

Dokumen ini menjelaskan modul pemantauan calon pengantin/customer bagi Admin pada **WASANA Mobile** (`AdminClientsScreen` & `AdminClientDetailScreen`).

---

## 1. Daftar Klien (`AdminClientsScreen`)

- Sumber data: `GET /api/v1/admin/clients` (pagination 15 item per halaman).
- **Cakupan Akun:** Backend hanya mengembalikan akun dengan `role = customer`; akun `admin` serta field autentikasi (`password`, `remember_token`, access token) tidak pernah diekspos.
- **Pencarian & Filter:**
  - Pencarian dengan **debounce 350 ms** untuk nama lengkap, nomor WhatsApp, atau alamat email klien.
  - Filter rentang tanggal registrasi (`date_from` & `date_to` dalam format `YYYY-MM-DD`) beserta `InputChip` filter aktif dan tombol *Reset Filter*.
- Setiap kartu klien menampilkan avatar inisial, nama, nomor WhatsApp, email (bila ada), jumlah total booking, tanggal registrasi WIB, serta ringkasan booking terbaru.

---

## 2. Detail Klien & Riwayat Booking (`AdminClientDetailScreen`)

- Sumber data: `GET /api/v1/admin/clients/{id}`.
- Menampilkan:
  - Identitas customer (nama lengkap, badge `Role: Customer`, nomor WhatsApp, email, tanggal bergabung `WIB`, total booking).
  - Tombol **Hubungi via WhatsApp** menggunakan `WhatsAppLauncher` (`https://wa.me/<nomor>?text=<encoded>`).
  - **Ringkasan Status Booking:** Menampilkan jumlah masing-masing status booking milik klien (`pending`, `confirmed`, `completed`, dll.).
  - **Riwayat Booking Klien:** Daftar seluruh booking customer beserta kode booking, nama pasangan, nama & harga paket snapshot, tanggal/jam acara, dan `StatusBadge`. Setiap item dapat diketuk untuk langsung membuka `/admin/bookings/:id` (`AdminBookingDetailScreen`).

---

## 3. Batasan MVP (Read-Only)

- Manajemen klien di MVP bersifat **read-only**: tidak tersedia aksi hapus akun customer maupun ubah/reset password customer oleh admin.
