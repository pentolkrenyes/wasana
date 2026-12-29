# Booking Workflow, Concurrency Locking & Idempotency — WASANA Mobile

Dokumen ini menjelaskan alur bisnis dan implementasi teknis Booking Engine pada **PHASE 5**.

---

## 1. Alur Pembuatan Booking (Customer)

1. Customer yang sudah login (`role: customer`) mengirim `POST /api/v1/bookings`.
2. [StoreBookingRequest.php](../backend/app/Http/Requests/Api/V1/Booking/StoreBookingRequest.php) memvalidasi:
   - Paket harus aktif dan belum di-soft-delete (`packages.is_active = 1` & `deleted_at IS NULL`).
   - Nomor WhatsApp dinormalisasi melalui `PhoneNormalizer` (`628...`).
   - `event_date` berformat `Y-m-d` dan minimal hari ini berdasarkan zona waktu `Asia/Jakarta`.
   - Field yang dikendalikan sistem (`booking_code`, `status`, `price`, `package_price_snapshot`, `package_name_snapshot`, `package_features_snapshot`, `user_id`, `internal_note`, `confirmed_event_date`) ditolak dengan `422` (`prohibited`).
3. [BookingService::createCustomerBooking()](../backend/app/Services/BookingService.php) berjalan dalam `DB::transaction()`:
   - Menghasilkan `booking_code` unik non-sekuensial berformat `WSN-YYYYMMDD-XXXXXX` via [BookingCodeGenerator.php](../backend/app/Support/BookingCodeGenerator.php).
   - Menetapkan `user_id` dari akun login dan `status = pending`.
   - Mengambil nama, harga integer Rupiah, dan fasilitas terurut langsung dari paket aktif di database lalu menyimpannya sebagai snapshot (`package_name_snapshot`, `package_price_snapshot`, `package_features_snapshot`).
   - Mencatat log status awal pada `booking_status_logs` (`old_status = null`, `new_status = pending`, `changed_by = customer->id`).

---

## 2. Mekanisme Idempotency (`Idempotency-Key`)

Untuk mencegah booking ganda akibat retry jaringan atau double-tap:

1. Client mengirim header opsional `Idempotency-Key: <UUID>` (1–64 karakter).
2. Backend menghitung SHA-256 dari payload canonical yang telah dinormalisasi (`idempotency_hash`).
3. Di dalam transaksi (`lockForUpdate` pada `(user_id, idempotency_key)`) serta dibackup oleh constraint database `UNIQUE (user_id, idempotency_key)`:
   - **Key sama + payload sama:** mengembalikan booking yang sudah tercatat (`200 OK`) tanpa membuat baris baru.
   - **Key sama + payload berbeda:** ditolak dengan `409 Conflict` (`code: IDEMPOTENCY_CONFLICT`).
   - **Key berbeda (atau user berbeda memakai string UUID yang sama):** membuat booking baru (`201 Created`).
   - Jika dua request paralel mengirim key yang sama secara bersamaan, `QueryException` unique key ditangkap setelah rollback dan diselesaikan secara aman sesuai kecocokan `idempotency_hash`.

---

## 3. Siklus Hidup & Transisi Status

Enum [BookingStatus.php](../backend/app/Enums/BookingStatus.php) mendefinisikan transisi yang diizinkan:

```mermaid
stateDiagram-v2
    [*] --> pending
    pending --> contacted
    pending --> negotiation
    pending --> waiting_confirmation
    pending --> confirmed
    pending --> cancelled

    contacted --> negotiation
    contacted --> waiting_confirmation
    contacted --> confirmed
    contacted --> cancelled

    negotiation --> waiting_confirmation
    negotiation --> confirmed
    negotiation --> cancelled

    waiting_confirmation --> confirmed
    waiting_confirmation --> cancelled

    confirmed --> completed
    confirmed --> cancelled : catatan alasan wajib
```

- `completed` dan `cancelled` adalah **status terminal** dan tidak dapat diubah lagi.
- Perubahan dari `confirmed` ke `cancelled` hanya dapat dilakukan admin dan **wajib** menyertakan `note` alasan pembatalan (`422` bila kosong).
- Setiap perubahan status dicatat dalam `booking_status_logs` (`booking_id`, `changed_by`, `old_status`, `new_status`, `note`).

---

## 4. Aturan Double Booking & Strategi Date Locking (3 Lapis)

**Kebijakan MVP:** Maksimal **1 booking berstatus `confirmed`** pada satu tanggal kalender secara global. Status `pending`, `contacted`, `negotiation`, `waiting_confirmation`, `completed`, dan `cancelled` tidak menahan tanggal.

Perlindungan race condition saat konfirmasi (`BookingService::updateStatusByAdmin()`) menerapkan **3 lapis penguncian** yang kompatibel dengan MySQL `8.0.30` dan SQLite:

1. **MySQL Per-Date Advisory Mutex (`GET_LOCK` / `RELEASE_LOCK`):**
   Saat driver adalah `mysql` dan status tujuan `confirmed`, transaksi memperoleh mutex `wasana_booking_confirm_<YYYY-MM-DD>` sebelum menyentuh baris InnoDB. Ini menserialisasi dua admin yang mengonfirmasi tanggal yang sama secara bersamaan dan mencegah deadlock gap-lock InnoDB.
2. **Ordered Row-Level Locking (`lockForUpdate`):**
   Di dalam `DB::transaction()`, seluruh baris booking pada `event_date` tersebut dikunci dalam urutan menaik `ORDER BY id` sebelum mengecek konflik, sehingga tidak ada deadlock silang antar transaksi.
3. **Database Unique Constraint (`confirmed_event_date`):**
   Kolom nullable `bookings.confirmed_event_date` (unique index) secara otomatis disinkronkan oleh `Booking::booted()`:
   - Bernilai `event_date` ketika `status === confirmed`.
   - Bernilai `NULL` untuk status lainnya (`pending`, `cancelled`, `completed`, dll.).
   Jika dua proses tetap berpacu di level SQL, database menolak duplikasi tanggal non-NULL secara atomik, transaksi di-rollback (status & log tidak berubah), dan API mengembalikan `409 Conflict` (`code: BOOKING_DATE_CONFLICT`).

Ketika booking `confirmed` diubah ke `cancelled` atau `completed`, `confirmed_event_date` otomatis menjadi `NULL` sehingga tanggal tersebut langsung tersedia kembali.

---

## 5. Privasi `internal_note` & Isolasi Customer

- Customer hanya dapat membaca booking miliknya (`GET /api/v1/my-bookings`, `GET /api/v1/my-bookings/{id}`); akses ke ID booking milik user lain mengembalikan `404 Not Found`.
- [CustomerBookingResource.php](../backend/app/Http/Resources/CustomerBookingResource.php) **tidak pernah** menyertakan `internal_note`, `idempotency_key`, `idempotency_hash`, maupun `confirmed_event_date`.
- [AdminBookingResource.php](../backend/app/Http/Resources/AdminBookingResource.php) memperluas view dengan `internal_note`, detail `customer`, dan informasi admin `changed_by` pada `status_logs`.

---

## 6. Komunikasi WhatsApp (MVP)

Aplikasi tidak mengirim pesan WhatsApp otomatis dari server. API menormalkan nomor WhatsApp ke format `628...` dan menyediakan field `whatsapp_url` (`https://wa.me/628...`) agar admin atau pengguna dapat membuka WhatsApp secara manual melalui tombol di aplikasi mobile.
