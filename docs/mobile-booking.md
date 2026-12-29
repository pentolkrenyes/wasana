# Mobile Booking Flow & Idempotency — WASANA Mobile

Dokumen ini menjelaskan implementasi pemesanan customer, pencegahan booking ganda (`Idempotency-Key`), penanganan konflik tanggal `409`, dan tampilan riwayat/timeline status di aplikasi Flutter.

---

## 1. Alur Pemesanan End-to-End

1. **Pemicu Booking (`PackageListScreen` / `PackageDetailScreen`):**
   - Jika pengguna belum login, menekan tombol booking mengarahkannya ke `/login`.
   - Jika sudah login (`customer`), diarahkan ke `/bookings/create?packageId=<id>`.
2. **Formulir Booking (`CustomerBookingFormScreen`):**
   - Dikelompokkan menjadi 4 bagian:
     - **A. Informasi Pengantin:** Nama pengantin wanita, pria, nomor WhatsApp (diisi otomatis dari profil, tetap dapat diperiksa/diubah).
     - **B. Informasi Acara:** Dropdown jenis acara, pemilih tanggal (`firstDate: DateFormatter.todayInJakarta()` untuk mencegah tanggal lampau serta bebas pergeseran UTC), pemilih jam WIB (`HH:mm`), nama venue, dan alamat lengkap.
     - **C. Paket Wedding:** Pilihan paket aktif beserta harga terbaru yang ditampilkan read-only.
     - **D. Catatan:** Input opsional dengan batas panjang 500 karakter di UI.
3. **Ringkasan & Dialog Konfirmasi (`BookingSummaryScreen`):**
   - Meninjau seluruh data, daftar lengkap fasilitas, dan harga sebelum pengiriman.
   - Menekan **Konfirmasi Booking** memicu dialog konfirmasi eksplisit: *"Pastikan seluruh informasi pemesanan sudah benar sebelum mengirim permintaan booking kepada WASANA."*

---

## 2. Idempotency Client-Side (`BookingSubmissionNotifier`)

- Setiap kali draft dipersiapkan (`prepareDraft`), `BookingSubmissionNotifier` menghitung `payloadSignature` kanonis dari seluruh field yang dinormalisasi (`packageId`, nama pengantin, telepon `628...`, jenis acara, `event_date`, `event_time`, lokasi, alamat, catatan).
- `UuidGenerator.v4()` menghasilkan `Idempotency-Key` UUID v4 berbasis `Random.secure()` dan mengikatnya ke `boundPayloadSignature`.
- **Anti Double Submit:** Saat `isSubmitting == true`, panggilan `submit()` berulang langsung diabaikan.
- **Retry Pasca Timeout/Network Error:** Key yang **sama persis** dipertahankan apabila request gagal karena timeout/jaringan sehingga percobaan ulang mengembalikan replay idempotent (`200`) atau mencegah duplikasi.
- **Booking Baru / Payload Berubah:** Key direset setelah sukses atau diganti bila `payloadSignature` berubah.
- Harga **tidak pernah** dikirim ke backend sebagai sumber kebenaran; server membaca paket aktif dan mengembalikan snapshot resmi.

---

## 3. Penanganan Status HTTP & Halaman Sukses

- **`201 Created` / `200 OK`:** Menampilkan [booking_success_screen.dart](../mobile/lib/features/customer/bookings/presentation/booking_success_screen.dart) berisi kode booking aktual (`WSN-...`), status aktual (`Menunggu Diproses`), snapshot paket, dan tombol menuju **Booking Saya**, **WhatsApp WASANA**, atau **Beranda**.
- **`409 Conflict` (`BOOKING_DATE_CONFLICT` / `IDEMPOTENCY_CONFLICT`):** Menampilkan pesan ramah *"Tanggal tersebut mengalami konflik dengan pemesanan lain. Silakan pilih tanggal lain atau hubungi tim WASANA."*
- **`422 Unprocessable Entity`:** Menampilkan pesan validasi spesifik dari backend agar pengguna dapat menekan **Ubah Data** dan memperbaiki formulir.

---

## 4. Booking Saya & Timeline Status

- **Daftar Booking (`MyBookingsScreen`):** Memuat `GET /api/v1/my-bookings` dengan filter `ChoiceChip` untuk `Semua` dan seluruh 7 `BookingStatus`, pull-to-refresh, serta pagination.
- **Detail & Timeline (`MyBookingDetailScreen`):** Memuat `GET /api/v1/my-bookings/{id}` (menangani `404` dengan *"Booking Tidak Ditemukan"*), menampilkan snapshot paket & harga, riwayat status log aktual, serta timeline visual 6 tahap (*Booking Dibuat*, *Admin Menghubungi*, *Konsultasi*, *Menunggu Konfirmasi*, *Dikonfirmasi*, *Selesai*, plus status pembatalan bila `cancelled`).
- Tahapan yang belum tercapai digambarkan eksplisit sebagai belum selesai; field `internal_note` admin tidak pernah ditampilkan dan customer tidak memiliki kontrol ubah status.
