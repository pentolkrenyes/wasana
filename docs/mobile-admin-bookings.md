# Manajemen Booking Admin — WASANA Mobile

Dokumen ini menjelaskan modul pengelolaan booking untuk Admin pada **WASANA Mobile** (`AdminBookingsScreen`, `AdminBookingDetailScreen`, dan `AdminBookingStatusDialog`).

---

## 1. Daftar Booking (`AdminBookingsScreen`)

- Sumber data: `GET /api/v1/admin/bookings` (pagination 15 item per halaman via tombol *Muat Lebih Banyak*).
- **Pencarian & Filter:**
  - Pencarian dengan **debounce 350 ms** untuk kode booking (`WSN-...`), nama calon pengantin, atau nomor WhatsApp.
  - Filter `ChoiceChip` untuk 7 status booking (`Semua`, `Menunggu Diproses`, `Sudah Dihubungi`, `Konsultasi`, `Menunggu Konfirmasi`, `Dikonfirmasi`, `Selesai`, `Dibatalkan`).
  - Filter rentang tanggal acara (`date_from` & `date_to` dalam format `YYYY-MM-DD`) beserta tombol **Reset Filter**.
- Setiap kartu menampilkan kode booking, nama pasangan pengantin, nomor WhatsApp, nama paket snapshot, tanggal acara Indonesia (`Asia/Jakarta`), harga snapshot Rupiah, dan `StatusBadge`.

---

## 2. Detail Booking, Snapshot, & Privasi Catatan Internal (`AdminBookingDetailScreen`)

- Sumber data: `GET /api/v1/admin/bookings/{id}`.
- Menampilkan:
  - **Header Booking:** Kode booking `WSN-...`, waktu pengajuan (`WIB`), badge status saat ini, tombol aksi ubah status, dan tombol **Hubungi Pengantin**.
  - **Informasi Pengantin & Pemesan:** Nama calon pengantin wanita, pria, nomor WhatsApp, nama pemesan, dan email customer (bila tersedia).
  - **Informasi Acara:** Jenis acara, tanggal acara (`Asia/Jakarta` non-shifting), jam acara (`HH:mm WIB`), lokasi/venue, dan alamat lengkap.
  - **Snapshot Paket:** `package_name_snapshot`, `package_price_snapshot`, `package_crew_count_snapshot`, dan daftar `package_features_snapshot` **saat booking dibuat** — tidak membaca harga katalog paket terbaru agar histori booking tetap konsisten.
  - **Catatan Customer & Catatan Internal Admin:** `internal_note` ditampilkan khusus pada layar Admin dan tidak pernah muncul pada layar/endpoint Customer.
  - **Riwayat Status (`status_logs`):** Menampilkan urutan perubahan (`old_status` -> `new_status`), aktor perubahan, catatan, dan waktu WIB.

---

## 3. Aturan Transisi Status & Perlindungan Double Booking (`AdminBookingStatusDialog`)

- Sumber data pembaruan: `PATCH /api/v1/admin/bookings/{id}/status`.
- **Transisi Sesuai Enum `BookingStatus` Backend:**
  - `pending` -> `contacted`, `negotiation`, `waiting_confirmation`, `confirmed`, `cancelled`
  - `contacted` -> `negotiation`, `waiting_confirmation`, `confirmed`, `cancelled`
  - `negotiation` -> `waiting_confirmation`, `confirmed`, `cancelled`
  - `waiting_confirmation` -> `confirmed`, `cancelled`
  - `confirmed` -> `completed`, `cancelled` (wajib menyertakan alasan pembatalan non-kosong)
  - `completed` & `cancelled` -> status terminal (dialog & tombol ubah status terkunci di UI serta divalidasi backend)
- **Penanganan HTTP Error:**
  - **`409 Conflict` (Tabrakan Tanggal):** Apabila tanggal acara sudah terkunci oleh booking berstatus `confirmed` lain, UI mempertahankan status lokal dan menampilkan pesan:
    *"Tanggal acara sudah digunakan oleh booking lain. Silakan periksa kalender pemesanan."*
  - **`422 Unprocessable Entity`:** Menampilkan pesan validasi dari backend.
  - **`401 Unauthorized`:** Membersihkan sesi lokal dan mengarahkan admin kembali ke login.
  - **`403 Forbidden`:** Menampilkan pesan akses ditolak.
- Setelah status berhasil diperbarui, provider menyegarkan `adminBookingDetailProvider`, `adminBookingsProvider`, dan `adminDashboardProvider`.

---

## 4. Aksi WhatsApp Admin

- Tombol **Hubungi Pengantin** menggunakan `WhatsAppLauncher` untuk membuka tautan `https://wa.me/<nomor>?text=<encoded>` dengan pesan pembuka resmi WASANA berisi kode booking dan nama pasangan.
- Pembukaan WhatsApp hanya dipicu ketika admin menekan tombol secara eksplisit (tidak mengirim pesan otomatis).
