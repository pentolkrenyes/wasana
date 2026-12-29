# AGENTS.md — WASANA Mobile Application

> **Dokumen instruksi utama untuk AI coding agent dan developer.**
> Baca dokumen ini sebelum memeriksa, membuat, mengubah, menguji, atau merilis kode WASANA Mobile.
>
> **Tujuan dokumen:** memandu pengembangan penuh dari pemeriksaan awal repository sampai aplikasi siap diuji, dibangun, didokumentasikan, dan diserahkan. Kerjakan fase secara berurutan. Jangan menganggap suatu fase selesai hanya karena file sudah dibuat; fase selesai setelah kriteria penerimaan dan pengujian terkait terpenuhi.

---

## 0. Ringkasan Proyek dan Keputusan Final

| Item | Keputusan |
|---|---|
| Nama aplikasi | WASANA Mobile |
| Bisnis | WASANA Wedding Organizer |
| Tagline | “Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.” |
| Platform | Android dan iOS |
| Teknologi mobile | Flutter dan Dart |
| Backend | Laravel REST API |
| Database | MySQL |
| Autentikasi API | Laravel Sanctum token untuk mobile |
| State management | Riverpod |
| HTTP client | Dio |
| Routing | GoRouter |
| Penyimpanan token | Flutter Secure Storage |
| Role | `admin` dan `customer` |
| Target | MVP sederhana, stabil, aman, dapat dikembangkan |
| Bahasa UI | Bahasa Indonesia |
| Zona waktu bisnis | `Asia/Jakarta` |
| WhatsApp WASANA | `0858 6975 7356` |
| WhatsApp link number | `6285869757356` |

### Tujuan utama MVP

1. Calon pengantin dapat melihat profil, paket, dan galeri WASANA.
2. Calon pengantin dapat membuat akun, melakukan booking, serta melihat status booking miliknya.
3. Admin dapat melihat dan mengelola booking, mengelola paket, serta melihat data klien.
4. Semua data penting tersimpan di MySQL dan diakses melalui API Laravel.
5. Satu aplikasi Flutter menampilkan navigasi yang sesuai dengan role akun.

### Bukan target MVP

Jangan membangun fitur berikut kecuali pemilik proyek memintanya secara eksplisit:

- Payment gateway atau pembayaran otomatis.
- Akuntansi lengkap, invoice otomatis, dan laporan laba-rugi.
- Manajemen crew dan penjadwalan crew kompleks.
- Manajemen vendor kompleks.
- Rundown, checklist, dan project management acara.
- Chat internal.
- Kontrak digital dan tanda tangan elektronik.
- Push notification.
- WhatsApp Business API atau pengiriman pesan otomatis.
- Portal klien terpisah dari aplikasi mobile.
- Multi-cabang, multi-perusahaan, atau multi-tenant.

Gunakan tombol WhatsApp yang membuka aplikasi WhatsApp setelah pengguna menekannya. Status booking diperbarui ketika aplikasi mengambil ulang data; push notification tidak termasuk MVP.

---

## 1. Mandat dan Cara Kerja Agent

### 1.1 Aturan wajib

- Baca `AGENTS.md` ini sebelum memulai pekerjaan.
- Periksa repository dan environment sebelum mengubah kode.
- Identifikasi fase yang sedang dikerjakan dan pekerjaan yang sudah selesai.
- Pertahankan kode yang sudah ada. Jangan menghapus atau menimpa file tanpa memahami dampaknya.
- Jangan melakukan reset database, penghapusan data, atau operasi destruktif tanpa persetujuan eksplisit pemilik proyek.
- Buat perubahan sekecil dan seterarah mungkin.
- Selesaikan satu fase sebelum berpindah ke fase berikutnya.
- Jalankan formatter, analyzer, dan test yang relevan setelah perubahan.
- Jangan mengklaim fitur selesai jika belum dijalankan dan diuji.
- Jangan membuat tombol, menu, endpoint, atau halaman palsu.
- Jangan menaruh credential, token, password, private key, atau secret di source code.
- Jangan menonaktifkan validasi TLS/certificate untuk mengatasi masalah koneksi.
- Jangan menggunakan data dummy pada production. Data seeder hanya untuk development, demo, atau pengujian.
- Jika ada detail yang belum ditentukan, pilih solusi sederhana dan aman, tulis asumsi di dokumentasi, dan jangan menambah fitur di luar MVP.
- Jika instruksi ini bertentangan dengan implementasi existing, periksa dampaknya dan laporkan sebelum melakukan refactor besar.

### 1.2 Siklus kerja untuk setiap fase

Untuk setiap fase, lakukan urutan berikut:

1. **Inspect:** baca file terkait, status repository, dependency, dan konfigurasi.
2. **Plan:** tulis rencana singkat dan daftar file/area yang akan diubah.
3. **Implement:** buat kode yang diperlukan sesuai arsitektur.
4. **Validate:** jalankan formatter, static analysis, test, dan pemeriksaan manual yang relevan.
5. **Fix:** perbaiki semua error yang ditemukan sebelum menyatakan fase selesai.
6. **Document:** perbarui dokumentasi dan catatan progres.
7. **Report:** laporkan hasil, file penting yang berubah, perintah yang dijalankan, hasil test, dan sisa pekerjaan.

Jangan berhenti hanya pada pembuatan rancangan atau potongan kode. Implementasikan pekerjaan ke repository apabila tool dan environment memungkinkan.

### 1.3 Kondisi blocker

Jika pekerjaan terhalang oleh akses, credential, perangkat, layanan eksternal, atau tool yang tidak tersedia:

- Jangan mengarang hasil.
- Selesaikan bagian yang tidak terhalang.
- Dokumentasikan blocker dengan jelas.
- Sebutkan tindakan manual yang dibutuhkan pemilik proyek.
- Lanjutkan ke pekerjaan lain yang tidak bergantung pada blocker tersebut.

### 1.4 Catatan progres

Buat dan pelihara `docs/progress.md` yang berisi:

- Fase aktif.
- Fase yang sudah selesai.
- Perubahan utama.
- Test yang sudah dijalankan dan hasilnya.
- Blocker atau keputusan yang menunggu.
- Langkah berikutnya.

Jangan mengubah status fase menjadi `done` sebelum acceptance criteria terpenuhi.

---

## 2. Teknologi, Versi, dan Struktur Arsitektur

### 2.1 Mobile

Gunakan:

- Flutter stable.
- Dart yang kompatibel dengan Flutter SDK.
- Material 3 dengan theme WASANA.
- Riverpod untuk state management.
- Dio untuk REST API.
- GoRouter untuk navigasi.
- Flutter Secure Storage untuk token.
- Package image picker hanya jika fitur upload memang diperlukan.
- Package launcher/link hanya bila dibutuhkan untuk membuka WhatsApp.

Pilih versi package yang kompatibel pada saat implementasi. Jangan menebak nomor versi. Periksa `flutter --version`, dokumentasi package, dan hasil dependency resolution. Jangan memasang package deprecated tanpa alasan yang terdokumentasi.

### 2.2 Backend

Gunakan:

- Laravel versi stabil yang kompatibel dengan versi PHP di environment.
- PHP 8.3 atau versi yang secara resmi didukung versi Laravel terpilih.
- REST API dengan prefix `/api/v1`.
- Laravel Sanctum untuk token mobile.
- MySQL.
- Laravel Form Request untuk validasi request.
- API Resource atau response transformer yang konsisten.
- Policy, middleware, dan/atau Gate untuk authorization.

Jangan memaksakan versi Laravel atau PHP yang tidak kompatibel dengan environment. Catat versi final pada `docs/development.md`.

### 2.3 Arsitektur komunikasi

```text
┌───────────────────────────────┐
│       WASANA Flutter App      │
│                               │
│  Customer UI   Admin UI       │
│       │           │           │
│       └─────┬─────┘           │
│             │ Dio / JSON      │
└─────────────┼─────────────────┘
              │ HTTPS
              ▼
┌───────────────────────────────┐
│        Laravel REST API       │
│ Auth • Validation • Roles     │
│ Booking • Packages • Clients  │
└─────────────┬─────────────────┘
              │ Eloquent
              ▼
┌───────────────────────────────┐
│           MySQL               │
│ Users • Packages • Bookings   │
│ Status Logs • Galleries       │
└───────────────────────────────┘
```

### 2.4 Struktur repository

Gunakan satu folder induk:

```text
wasana/
├── AGENTS.md
├── README.md
├── .gitignore
├── docs/
│   ├── architecture.md
│   ├── database.md
│   ├── api.md
│   ├── development.md
│   ├── testing.md
│   ├── deployment.md
│   ├── build-android.md
│   ├── build-ios.md
│   └── progress.md
├── mobile/
│   ├── pubspec.yaml
│   ├── analysis_options.yaml
│   ├── assets/
│   │   ├── images/
│   │   ├── icons/
│   │   └── fonts/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/
│   │   ├── core/
│   │   │   ├── config/
│   │   │   ├── constants/
│   │   │   ├── errors/
│   │   │   ├── network/
│   │   │   ├── router/
│   │   │   ├── storage/
│   │   │   ├── theme/
│   │   │   └── utils/
│   │   ├── shared/
│   │   │   ├── models/
│   │   │   └── widgets/
│   │   └── features/
│   │       ├── auth/
│   │       ├── home/
│   │       ├── packages/
│   │       ├── booking/
│   │       ├── gallery/
│   │       ├── profile/
│   │       └── admin/
│   └── test/
└── backend/
    ├── app/
    ├── bootstrap/
    ├── config/
    ├── database/
    │   ├── factories/
    │   ├── migrations/
    │   └── seeders/
    ├── routes/
    ├── storage/
    └── tests/
```

Struktur boleh mengikuti standar framework jika ada alasan teknis. Jangan membuat struktur berlapis berlebihan untuk MVP.

---

## 3. Identitas Visual dan Pedoman UI/UX

### 3.1 Palet warna

| Peran | Nama | Hex |
|---|---|---|
| Primary | Black | `#100E0B` |
| Secondary | Dark Brown | `#30251C` |
| Accent | Champagne Gold | `#B69A70` |
| Background | Ivory | `#F4EFE5` |
| Surface | White / warm ivory | `#FFFFFF` / `#FAF8F3` |
| Text utama | Near black | `#171411` |
| Text sekunder | Muted brown/gray | `#766F66` |

Pastikan kontras teks dan background cukup untuk keterbacaan. Warna brand tidak boleh mengalahkan aksesibilitas.

### 3.2 Karakter desain

- Luxury, elegant, minimalist, professional.
- Serif elegan untuk judul; sans-serif modern untuk isi.
- Gunakan foto wedding berkualitas sebagai visual utama.
- Gunakan champagne gold sebagai aksen, bukan untuk semua elemen.
- Hindari ornamen berlebihan, gradient mencolok, glow, dan animasi berlebihan.
- Jangan mengganti atau mendesain ulang logo WASANA.
- Jika asset logo/foto belum tersedia, gunakan placeholder yang diberi label jelas dan dokumentasikan asset yang dibutuhkan. Jangan mencari atau menggunakan foto orang lain sebagai dokumentasi asli WASANA tanpa izin.
- Pertahankan gaya visual konsisten di layar Customer dan Admin.

### 3.3 Standar UX

Setiap layar yang memuat data harus menyediakan keadaan yang sesuai:

- Loading.
- Loaded/content.
- Empty state.
- Error state dengan tombol coba lagi jika relevan.
- Offline/network error yang mudah dipahami.
- Form validation state.
- Success feedback.

Ketentuan tambahan:

- Hindari overflow pada ukuran layar kecil.
- Gunakan format Rupiah `Rp1.500.000`.
- Gunakan format tanggal Indonesia yang mudah dibaca.
- Konfirmasi sebelum tindakan yang mengubah status atau menghapus/mengarsipkan data.
- Jangan menampilkan stack trace, detail database, atau pesan teknis kepada pengguna akhir.
- Gunakan komponen bersama agar tampilan konsisten.

---

## 4. Role, Autentikasi, dan Navigasi

### 4.1 Role

Gunakan role string yang konsisten:

- `admin`
- `customer`

### 4.2 Customer dapat

- Registrasi dan login.
- Melihat beranda, paket, detail paket, dan galeri.
- Membuat booking.
- Melihat daftar dan detail booking miliknya sendiri.
- Melihat perubahan status booking yang aman ditampilkan.
- Mengubah profil dan nomor WhatsApp.
- Logout.

Customer tidak dapat:

- Membuka endpoint admin.
- Membaca atau mengubah booking milik orang lain.
- Mengubah status booking.
- Mengelola paket, galeri, atau akun admin.
- Mendaftarkan diri sebagai admin.

### 4.3 Admin dapat

- Melihat dashboard ringkasan.
- Melihat, mencari, dan memfilter semua booking.
- Melihat detail booking dan data customer.
- Mengubah status booking sesuai aturan transisi.
- Menambahkan catatan internal.
- Mengelola paket dan fasilitas.
- Melihat daftar customer dan riwayat booking.
- Mengubah profil dan password sendiri.

### 4.4 Registrasi dan login

Registrasi publik hanya membuat role `customer`.

Data registrasi:

- Nama lengkap.
- Nomor WhatsApp.
- Email opsional.
- Password.

Jika email digunakan, email harus unik dan formatnya valid. Nomor telepon harus dinormalisasi sebelum disimpan agar tidak terjadi duplikasi akibat format berbeda.

Login menerima identifier yang sudah disepakati (nomor WhatsApp atau email) dan password. Dokumentasikan format final pada API.

Akun admin dibuat melalui seeder/command aman atau proses administrasi backend. Jangan menulis password admin default langsung ke repository. Gunakan environment variable atau perintah pembuatan admin interaktif yang aman.

### 4.5 Token

- Gunakan Laravel Sanctum personal access token untuk aplikasi mobile.
- Revoke token ketika logout.
- Simpan token menggunakan secure storage.
- Jangan simpan token di SharedPreferences biasa atau log.
- Jika menerima `401`, bersihkan sesi lokal dan arahkan pengguna ke login.
- Jangan menganggap role yang disimpan di perangkat sebagai sumber otoritas; backend tetap harus memverifikasi role.

### 4.6 Navigasi Customer

Bottom navigation empat menu:

1. **Beranda** — profil singkat, layanan, paket unggulan, galeri, kontak.
2. **Paket** — daftar paket dan detail paket.
3. **Booking Saya** — daftar dan detail booking milik customer.
4. **Profil** — profil, edit profil, logout.

Halaman auth:

- Login.
- Registrasi.

### 4.7 Navigasi Admin

1. **Dashboard** — statistik dan booking terbaru.
2. **Booking** — daftar, pencarian, filter, detail, ubah status.
3. **Paket** — CRUD paket dan fasilitas.
4. **Klien** — daftar dan detail customer.
5. **Profil** — profil admin, ubah password, logout.

Setelah autentikasi, arahkan ke home route sesuai role. Deep link ke route yang tidak diizinkan harus ditolak dan diarahkan ke halaman yang benar.

---

## 5. Isi dan Data Paket WASANA

Semua paket harus berasal dari backend/database. Jangan menanam harga atau fasilitas sebagai data permanen di UI Flutter.

### 5.1 Paket Aruna

- Harga awal: **Rp1.500.000**
- Jumlah crew: **4 orang**
- MC (Master of Ceremony)
- Qori
- Wedding Content Creator (WCC)
- Wedding Planner
- 1 kali meeting dengan klien
- Tim hadir 1 jam sebelum acara
- Pengecekan loading dan kesiapan acara
- Koordinasi dan konfirmasi vendor
- Durasi kerja 6–7 jam
- Konsultasi dan pendampingan gratis

### 5.2 Paket Maheswara

- Harga awal: **Rp2.000.000**
- Jumlah crew: **5 orang**
- MC (Master of Ceremony)
- Qori
- Wedding Content Creator (WCC)
- Wedding Planner
- 1 kali meeting dengan klien
- Tim hadir 1 jam sebelum acara
- Pengecekan loading dan kesiapan acara
- Koordinasi dan konfirmasi vendor
- Durasi kerja 6–7 jam
- Konsultasi dan pendampingan gratis

### 5.3 Paket Paramita

- Harga awal: **Rp2.500.000**
- Jumlah crew: **6 orang**
- MC (Master of Ceremony)
- Qori
- Wedding Content Creator (WCC)
- Wedding Planner
- Pendampingan persiapan selama 1 bulan
- Meeting dan koordinasi dengan vendor
- Pelepasan balon
- Gratis bubble guns
- Tim hadir 1 jam sebelum acara
- Koordinasi dan konfirmasi vendor
- Durasi kerja 6–7 jam
- Konsultasi dan pendampingan gratis

### 5.4 Aturan paket

- Admin dapat menambah dan mengedit paket.
- Admin dapat mengubah harga, deskripsi, jumlah crew, gambar, dan fasilitas.
- Paket nonaktif tidak dapat dipilih untuk booking baru.
- Paket yang sudah terhubung ke booking tidak boleh dihapus permanen hingga merusak histori.
- Untuk MVP, aksi hapus paket sebaiknya berupa soft delete atau menonaktifkan paket.
- Saat booking dibuat, simpan snapshot nama paket, harga, dan fasilitas agar perubahan paket tidak mengubah histori booking.

---

## 6. Alur Booking dan Aturan Bisnis

### 6.1 Form booking

Field:

- Nama calon pengantin pria.
- Nama calon pengantin wanita.
- Nomor WhatsApp.
- Jenis acara.
- Tanggal acara.
- Jam acara.
- Nama lokasi/venue.
- Alamat lengkap.
- Paket pilihan.
- Catatan tambahan (opsional).

Customer sudah login sebelum membuat booking. Data nomor WhatsApp boleh diisi otomatis dari profil, tetapi tetap dapat diperiksa dan dikonfirmasi.

### 6.2 Validasi booking

- Tanggal acara tidak boleh di masa lalu.
- Field wajib tidak boleh kosong.
- Nomor WhatsApp harus dinormalisasi dan divalidasi.
- Paket harus tersedia dan aktif pada saat booking dibuat.
- Harga harus diambil dari backend, bukan dipercaya dari payload Flutter.
- Tampilkan ringkasan dan konfirmasi sebelum submit.
- Cegah double submit akibat pengguna menekan tombol berulang kali.
- Tangani timeout/retry agar tidak membuat booking ganda. Gunakan idempotency key atau mekanisme pencegahan duplikasi yang sesuai.

### 6.3 Kode booking dan snapshot

- Buat kode booking unik dan mudah dibaca, misalnya prefiks `WSN` diikuti kombinasi tanggal/nomor acak yang tidak mudah ditebak.
- Keunikan kode dijamin database, bukan sekadar pengecekan di aplikasi.
- Simpan snapshot nama paket, harga, dan fasilitas pada saat booking dibuat.
- Jangan menerima nilai harga final dari client sebagai sumber kebenaran.

### 6.4 Status booking

Gunakan enum/string yang konsisten:

| Value | Label UI | Arti |
|---|---|---|
| `pending` | Menunggu Diproses | Permintaan baru diterima |
| `contacted` | Sudah Dihubungi | Admin telah menghubungi customer |
| `negotiation` | Konsultasi | Sedang membahas kebutuhan/layanan |
| `waiting_confirmation` | Menunggu Konfirmasi | Menunggu keputusan customer/admin |
| `confirmed` | Dikonfirmasi | Booking telah disetujui |
| `completed` | Selesai | Acara selesai |
| `cancelled` | Dibatalkan | Booking dibatalkan |

### 6.5 Transisi status

Validasi transisi harus dilakukan backend. Transisi default yang diperbolehkan:

```text
pending ──> contacted
pending ──> negotiation
pending ──> waiting_confirmation
pending ──> confirmed
pending ──> cancelled

contacted ──> negotiation
contacted ──> waiting_confirmation
contacted ──> confirmed
contacted ──> cancelled

negotiation ──> waiting_confirmation
negotiation ──> confirmed
negotiation ──> cancelled

waiting_confirmation ──> confirmed
waiting_confirmation ──> cancelled

confirmed ──> completed
confirmed ──> cancelled  (hanya admin, catatan alasan wajib)

completed dan cancelled adalah status terminal pada MVP.
```

Jika ada kebutuhan mengembalikan booking dari status terminal, jangan menambahkan transisi diam-diam. Minta keputusan pemilik proyek dan dokumentasikan.

### 6.6 Konflik tanggal

- Booking `pending`, `contacted`, `negotiation`, dan `waiting_confirmation` tidak mengunci tanggal.
- Sebelum mengubah status menjadi `confirmed`, backend memeriksa apakah ada booking lain berstatus `confirmed` pada tanggal acara yang sama.
- Kebijakan MVP: **maksimal satu booking WASANA yang berstatus `confirmed` untuk satu tanggal acara secara global**. Ini menyederhanakan pencegahan double booking karena kapasitas crew belum dikelola di MVP.
- Jika tanggal sudah dipakai, tolak konfirmasi dengan HTTP `409 Conflict` dan pesan yang jelas.
- Pemeriksaan dan perubahan status harus dilakukan dalam database transaction dan dengan strategi locking yang sesuai untuk mengurangi race condition ketika dua admin mengonfirmasi secara bersamaan.
- Jangan hanya memeriksa konflik di aplikasi Flutter.
- Booking `completed` atau `cancelled` tidak dianggap menahan tanggal.

### 6.7 Riwayat status

Setiap perubahan status wajib mencatat:

- Booking.
- Admin yang mengubah.
- Status sebelumnya.
- Status baru.
- Catatan/alasan jika ada.
- Timestamp.

Status awal `pending` juga dicatat sebagai log awal, dengan `old_status` null dan aktor sistem/customer sesuai implementasi yang terdokumentasi.

Catatan internal admin tidak boleh bocor ke endpoint customer. Jika perlu menampilkan catatan kepada customer, gunakan field terpisah yang memang ditujukan untuk publik.

### 6.8 Zona waktu

- Simpan tanggal acara sebagai date dan jam acara sebagai time bila tidak membutuhkan timestamp absolut.
- Konfigurasi zona waktu aplikasi untuk operasional Indonesia: `Asia/Jakarta`.
- Dokumentasikan strategi timestamp server/database dan konversinya.
- Format tanggal untuk UI dalam bahasa Indonesia.

---

## 7. Desain Database

Gunakan migration, model, factory, seeder, relasi Eloquent, index, foreign key, dan constraint.

### 7.1 `users`

Field minimal:

- `id`
- `name`
- `phone` (unique setelah normalisasi)
- `email` (nullable, unique jika ada)
- `password`
- `role` (`admin` atau `customer`)
- `created_at`, `updated_at`

Jangan pernah mengembalikan password/hash password dalam API Resource.

### 7.2 `packages`

- `id`
- `name`
- `slug` unique
- `description` nullable
- `price` decimal/integer rupiah dengan tipe yang aman
- `crew_count` unsigned integer
- `image` nullable
- `is_active` boolean
- timestamps
- soft delete bila diperlukan

### 7.3 `package_features`

- `id`
- `package_id` foreign key
- `feature_name`
- `sort_order` unsigned integer
- timestamps

### 7.4 `bookings`

- `id`
- `booking_code` unique
- `user_id` foreign key
- `package_id` foreign key
- `bride_name`
- `groom_name`
- `phone`
- `event_type`
- `event_date`
- `event_time`
- `venue`
- `venue_address`
- `notes` nullable
- `package_name_snapshot`
- `package_price_snapshot`
- `package_features_snapshot` JSON/struktur snapshot
- `status`
- timestamps
- soft delete hanya jika tidak menghilangkan histori penting

### 7.5 `booking_status_logs`

- `id`
- `booking_id` foreign key
- `changed_by` nullable foreign key ke users untuk aktor sistem
- `old_status` nullable
- `new_status`
- `note` nullable
- timestamps

### 7.6 `galleries`

- `id`
- `title`
- `description` nullable
- `category` nullable
- `image`
- `is_active` boolean
- timestamps

MVP hanya memerlukan endpoint baca galeri publik. Pengelolaan konten galeri dapat dilakukan melalui seeder/database atau ditambahkan pada fase berikutnya; jangan membuat menu admin galeri yang belum memiliki implementasi.

### 7.7 `app_settings`

- `id`
- `setting_key` unique
- `setting_value` text nullable
- timestamps

Simpan setting publik seperti tagline, nomor WhatsApp, Instagram, TikTok, dan informasi kontak. Jangan menyimpan credential rahasia di tabel ini.

### 7.8 Aturan integritas data

- Gunakan foreign key yang benar.
- Hindari cascade delete yang menghapus histori booking.
- Tambahkan index pada `booking_code`, `user_id`, `package_id`, `event_date`, `status`, dan field pencarian yang memang diperlukan.
- Tambahkan unique constraint untuk identitas unik.
- Gunakan transaction untuk pembuatan booking dan perubahan status yang kritis.
- Jangan menggunakan `float` untuk uang.
- Simpan uang sebagai integer rupiah atau decimal presisi tetap. Jangan melakukan operasi uang dengan floating-point.

---

## 8. REST API Contract

Prefix seluruh endpoint: `/api/v1`.

### 8.1 Format response standar

Success:

```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": {},
  "meta": null
}
```

Validation error:

```json
{
  "success": false,
  "message": "Data yang dikirim belum valid",
  "errors": {
    "event_date": ["Tanggal acara tidak boleh di masa lalu"]
  }
}
```

Conflict:

```json
{
  "success": false,
  "message": "Tanggal tersebut sudah memiliki booking yang dikonfirmasi",
  "code": "BOOKING_DATE_CONFLICT"
}
```

Gunakan HTTP status code yang sesuai: `200`, `201`, `204`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, dan `500`. Jangan mengirim stack trace atau query database pada production.

### 8.2 Endpoint autentikasi

| Method | Endpoint | Akses | Fungsi |
|---|---|---|---|
| POST | `/api/v1/register` | Publik | Registrasi customer |
| POST | `/api/v1/login` | Publik | Login |
| POST | `/api/v1/logout` | Auth | Revoke token saat ini |
| GET | `/api/v1/profile` | Auth | Profil pengguna |
| PUT | `/api/v1/profile` | Auth | Ubah profil |
| PUT | `/api/v1/profile/password` | Auth | Ubah password |

### 8.3 Endpoint publik

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/packages` | Daftar paket aktif |
| GET | `/api/v1/packages/{id}` | Detail paket aktif |
| GET | `/api/v1/gallery` | Galeri aktif |
| GET | `/api/v1/settings` | Informasi publik aplikasi |

### 8.4 Endpoint customer

| Method | Endpoint | Fungsi |
|---|---|---|
| POST | `/api/v1/bookings` | Membuat booking |
| GET | `/api/v1/my-bookings` | Daftar booking sendiri |
| GET | `/api/v1/my-bookings/{id}` | Detail booking sendiri |

`GET /my-bookings/{id}` wajib mencari berdasarkan ID dan user yang sedang login. Jangan mengambil berdasarkan ID saja.

### 8.5 Endpoint admin

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/admin/dashboard` | Ringkasan dashboard |
| GET | `/api/v1/admin/bookings` | Daftar booking |
| GET | `/api/v1/admin/bookings/{id}` | Detail booking |
| PATCH | `/api/v1/admin/bookings/{id}/status` | Ubah status booking |
| GET | `/api/v1/admin/clients` | Daftar customer |
| GET | `/api/v1/admin/clients/{id}` | Detail customer dan ringkasan booking |
| GET | `/api/v1/admin/packages` | Daftar semua paket termasuk nonaktif |
| POST | `/api/v1/admin/packages` | Tambah paket |
| PUT | `/api/v1/admin/packages/{id}` | Edit paket |
| DELETE | `/api/v1/admin/packages/{id}` | Nonaktifkan/arsipkan paket, bukan hapus histori |

### 8.6 Query dan pagination

Daftar booking admin mendukung query bila relevan:

- `search` — nama pasangan, nomor WhatsApp, atau kode booking.
- `status` — filter status.
- `date_from` dan `date_to` — rentang tanggal acara.
- `page` dan `per_page` — pagination.

Daftar customer dan paket admin juga menggunakan pagination jika jumlah data meningkat.

Jangan mengambil semua data sekaligus tanpa batas.

### 8.7 Kontrak payload utama

Registrasi:

```json
{
  "name": "Nama Pengguna",
  "phone": "6281234567890",
  "email": "email@example.com",
  "password": "password-kuat"
}
```

Login:

```json
{
  "identifier": "6281234567890",
  "password": "password-kuat"
}
```

Pembuatan booking:

```json
{
  "package_id": 1,
  "bride_name": "Nama Calon Pengantin Wanita",
  "groom_name": "Nama Calon Pengantin Pria",
  "phone": "6281234567890",
  "event_type": "Pernikahan",
  "event_date": "2027-06-20",
  "event_time": "09:00",
  "venue": "Nama Gedung",
  "venue_address": "Alamat lengkap lokasi acara",
  "notes": "Catatan tambahan"
}
```

Jangan menerima `price` dari payload booking sebagai sumber harga. Backend harus membaca harga paket aktif dan menyimpan snapshot sendiri.

Perubahan status admin:

```json
{
  "status": "confirmed",
  "note": "Booking dikonfirmasi setelah pengecekan jadwal"
}
```

### 8.8 API documentation

Dokumentasikan endpoint, auth requirement, payload, response, status code, validasi, dan contoh error pada `docs/api.md`. Jika membuat OpenAPI/Swagger, pastikan spesifikasinya sesuai implementasi nyata.

---

## 9. Arsitektur Implementasi Flutter

Gunakan pendekatan feature-first sederhana. Setiap feature minimal memisahkan:

- `data` — remote datasource, repository implementation, DTO/model.
- `domain` — entity/use case hanya jika kompleksitasnya bermanfaat.
- `presentation` — screen, widget, provider/controller.

Jangan membuat abstraksi terlalu banyak untuk fungsi sederhana.

### 9.1 Layer inti

- API client Dio dengan base URL dari konfigurasi environment.
- Interceptor untuk token.
- Error mapper untuk HTTP error dan network error.
- Secure token storage.
- Router dan redirect berdasarkan session/role.
- Theme dan komponen reusable.
- Formatter Rupiah dan tanggal.

### 9.2 Feature mobile

```text
features/
├── auth/
│   ├── data/
│   └── presentation/
├── home/
│   ├── data/
│   └── presentation/
├── packages/
│   ├── data/
│   └── presentation/
├── booking/
│   ├── data/
│   └── presentation/
├── gallery/
│   ├── data/
│   └── presentation/
├── profile/
│   ├── data/
│   └── presentation/
└── admin/
    ├── dashboard/
    ├── bookings/
    ├── packages/
    └── clients/
```

### 9.3 Perilaku jaringan

- Semua request memakai Dio melalui API client terpusat.
- Jangan membuat base URL tersebar di banyak file.
- Jangan menyimpan token pada log.
- Tangani timeout, no internet, server error, unauthorized, forbidden, not found, validation, dan conflict.
- Tampilkan pesan yang ramah pengguna.
- Sediakan refresh/retry untuk daftar data.
- Jangan membuat retry otomatis untuk request POST yang berisiko membuat data ganda kecuali idempotency telah diterapkan.

### 9.4 Environment mobile

Sediakan konfigurasi terpisah untuk development dan production, misalnya melalui `--dart-define` atau pendekatan konfigurasi yang aman.

Jangan hardcode URL `localhost` sebagai URL production. Ingat bahwa `localhost` pada perangkat fisik menunjuk ke perangkat itu sendiri, bukan komputer development.

Dokumentasikan konfigurasi base URL untuk:

- Android emulator.
- iOS simulator.
- Perangkat fisik di jaringan lokal.
- Backend production HTTPS.

---

## 10. Struktur dan Standar Implementasi Laravel

Gunakan konvensi Laravel dan pisahkan tanggung jawab dengan jelas.

Area utama:

- `routes/api.php` — definisi endpoint.
- `app/Models` — Eloquent model dan relationship.
- `app/Http/Controllers/Api/V1` — controller API.
- `app/Http/Requests` — request validation.
- `app/Http/Resources` — response resource bila digunakan.
- `app/Policies` — authorization bila relevan.
- `app/Services` — business logic jika kompleksitas membutuhkan.
- `database/migrations` — schema.
- `database/seeders` — paket awal dan data development.
- `tests/Feature` — feature test.

Prinsip:

- Controller tetap tipis.
- Validasi input menggunakan Form Request atau mekanisme terpusat.
- Otorisasi dilakukan di backend.
- Business logic booking dan konflik tanggal tidak diletakkan hanya di controller jika sudah kompleks.
- Gunakan transaction untuk operasi multi-tabel.
- Gunakan eager loading untuk mencegah N+1 query.
- Hindari mass assignment yang tidak aman.
- Gunakan `$fillable` atau `$guarded` secara sadar.
- Batasi field response melalui Resource/serializer.
- Gunakan pagination untuk list.
- Jangan mengembalikan model database secara mentah jika berpotensi membuka field internal.

---

# 11. Rencana Implementasi Full Phase sampai Final

> **Instruksi:** kerjakan phase sesuai urutan. Setiap phase memiliki pekerjaan, deliverable, test, dan acceptance criteria. Jangan lompat ke fase rilis sebelum fase sebelumnya lulus.

## PHASE 0 — Discovery, Audit Repository, dan Technical Plan

### Tujuan
Memahami kondisi awal dan memastikan teknologi yang tersedia sebelum mengubah file.

### Pekerjaan

1. Periksa root directory dan struktur file.
2. Periksa apakah `mobile/` dan `backend/` sudah ada.
3. Periksa Git status dan branch jika repository menggunakan Git.
4. Periksa versi:
   - `flutter --version`
   - `dart --version`
   - `php -v`
   - `composer --version`
   - versi MySQL/MariaDB yang tersedia.
5. Periksa apakah Android SDK, emulator, Java/JDK, Xcode, dan CocoaPods tersedia sesuai OS.
6. Periksa isi `.env`, tetapi jangan pernah menyalin secret ke laporan.
7. Periksa versi package dan kompatibilitas framework.
8. Catat keterbatasan environment.
9. Susun rencana implementasi yang sesuai repository.

### Deliverable

- `docs/development.md`
- `docs/progress.md`
- Catatan versi tool dan asumsi teknis.

### Acceptance criteria

- Kondisi awal repository diketahui.
- Tidak ada file existing yang terhapus.
- Versi teknologi yang dipilih kompatibel.
- Blocker environment tercatat.

---

## PHASE 1 — Bootstrap Repository dan Project Setup

### Tujuan
Membuat kerangka aplikasi mobile dan backend yang dapat dijalankan secara terpisah.

### Pekerjaan backend

1. Buat project Laravel di `backend/` jika belum tersedia.
2. Konfigurasikan koneksi MySQL melalui `.env` lokal.
3. Buat `.env.example` tanpa credential.
4. Pastikan route dasar API dapat diakses.
5. Konfigurasikan timezone aplikasi sesuai kebutuhan bisnis.
6. Pastikan error handling dan log berfungsi.

### Pekerjaan mobile

1. Buat project Flutter di `mobile/` jika belum tersedia.
2. Atur Android dan iOS target platform.
3. Tambahkan dependency utama yang kompatibel.
4. Buat `main.dart`, app widget, theme awal, dan halaman placeholder yang benar-benar dapat dijalankan.
5. Siapkan asset directory.
6. Siapkan environment config untuk API base URL.

### Pekerjaan repository

1. Buat `.gitignore` yang sesuai Flutter dan Laravel.
2. Jangan commit `.env`, signing key, keystore, provisioning profile, atau secret.
3. Buat README awal dengan setup singkat.
4. Pastikan `AGENTS.md` berada pada root repository.

### Test

- Backend dapat boot.
- Laravel route API dapat merespons.
- Flutter dapat menjalankan aplikasi awal di target yang tersedia.
- Dependency resolution berhasil.

### Deliverable

- Skeleton Laravel.
- Skeleton Flutter.
- `.env.example`.
- README awal.
- Catatan setup lokal.

### Acceptance criteria

- Kedua project dapat dijalankan tanpa error konfigurasi.
- Tidak ada secret di repository.
- Struktur folder konsisten.

---

## PHASE 2 — Database Schema, Model, Seeder, dan Relasi

### Tujuan
Membangun pondasi data yang konsisten.

### Pekerjaan

1. Buat migration seluruh tabel yang dijelaskan di Bagian 7.
2. Definisikan foreign key, index, unique constraint, nullable, default, dan delete behavior.
3. Buat Eloquent model dan relationship.
4. Buat factory jika dibutuhkan untuk test.
5. Buat seeder paket Aruna, Maheswara, dan Paramita beserta fasilitas persis sesuai data proyek.
6. Buat mekanisme seed admin yang aman dari environment/interaksi terminal.
7. Buat seeder galeri demonstrasi hanya dengan aset yang memang tersedia atau placeholder yang jelas ditandai.
8. Pastikan nilai harga menggunakan integer/decimal presisi tetap, bukan float.
9. Buat snapshot paket pada struktur booking.
10. Dokumentasikan ERD dan data dictionary.

### Test

- Migration fresh berhasil pada database development/test.
- Seeder berjalan tanpa duplikasi yang tidak disengaja.
- Relationship dapat diakses.
- Foreign key menolak referensi yang tidak valid.
- Harga dan snapshot tersimpan tepat.

### Deliverable

- Migration lengkap.
- Model dan relasi.
- Seeder paket dan admin.
- `docs/database.md`.

### Acceptance criteria

- Skema sesuai kebutuhan MVP.
- Data paket awal lengkap.
- Tidak ada penghapusan histori booking akibat cascade yang salah.
- Test database lulus.

---

## PHASE 3 — Backend Authentication dan Role Authorization

### Tujuan
Menyediakan sistem login aman untuk Customer dan Admin.

### Pekerjaan

1. Instal dan konfigurasi Laravel Sanctum sesuai versi Laravel.
2. Buat registrasi customer.
3. Buat login dengan identifier yang terdokumentasi.
4. Buat logout/revoke current token.
5. Buat endpoint profile dan update profile.
6. Buat update password dengan verifikasi password lama.
7. Buat middleware/policy admin.
8. Pastikan registrasi publik tidak menerima role admin.
9. Buat seeder atau command aman untuk akun admin.
10. Standarkan response dan error validation.
11. Tambahkan rate limiting pada login dan registrasi.

### Test

- Customer dapat registrasi dan login.
- Admin dapat login melalui akun yang dibuat aman.
- Password ter-hash.
- Logout membuat token lama tidak berlaku.
- Customer tidak dapat mengakses endpoint admin.
- Pengguna tanpa token menerima 401.
- Pengguna role salah menerima 403.
- Password atau hash tidak muncul di response.

### Deliverable

- Endpoint auth.
- Middleware/policy.
- Feature tests auth.
- Dokumentasi auth API.

### Acceptance criteria

- Autentikasi berjalan.
- Role enforcement dilakukan backend.
- Tidak ada registrasi admin publik.

---

## PHASE 4 — Backend Public API: Settings, Packages, dan Gallery

### Tujuan
Menyediakan data publik untuk aplikasi Flutter.

### Pekerjaan

1. Buat endpoint settings publik.
2. Buat endpoint daftar paket aktif.
3. Buat endpoint detail paket aktif.
4. Sertakan fasilitas paket dan URL gambar yang valid.
5. Buat endpoint daftar galeri aktif.
6. Tambahkan pagination bila diperlukan.
7. Sembunyikan paket nonaktif dari endpoint publik.
8. Gunakan Resource/serializer agar response konsisten.
9. Sediakan seed awal paket sesuai Bagian 5.

### Test

- Paket aktif muncul.
- Paket nonaktif tidak muncul ke customer.
- Detail paket valid.
- Fasilitas muncul sesuai urutan.
- Settings berisi nomor WA, sosial media, dan tagline.
- Response tidak mengandung field internal.

### Deliverable

- Public API.
- Seed data awal.
- Test feature public API.

### Acceptance criteria

- Data publik dapat diambil melalui API.
- Harga/fasilitas berasal dari database.

---

## PHASE 5 — Backend Booking Engine

### Tujuan
Membangun logika inti pembuatan dan pembacaan booking.

### Pekerjaan

1. Buat generator booking code unik.
2. Buat endpoint pembuatan booking customer.
3. Validasi field, tanggal, nomor WhatsApp, dan paket aktif.
4. Abaikan harga yang dikirim client; ambil harga dari database.
5. Simpan snapshot nama, harga, dan fasilitas.
6. Simpan status awal `pending`.
7. Simpan status log awal.
8. Buat endpoint daftar booking customer dengan pagination.
9. Buat endpoint detail booking yang membatasi akses berdasarkan user login.
10. Implementasikan pencegahan double submit/request duplikat.
11. Buat transaksi database untuk proses penyimpanan.
12. Buat resource customer yang tidak membocorkan catatan internal admin.

### Test

- Booking valid berhasil.
- Kode booking unik.
- Tanggal lampau ditolak.
- Paket nonaktif ditolak.
- Paket tidak ditemukan ditolak.
- Harga dikalkulasi backend.
- Snapshot tetap sama setelah harga paket berubah.
- Customer hanya membaca booking sendiri.
- Customer tidak dapat membaca booking customer lain meskipun ID diketahui.
- Request duplikat tidak membuat booking ganda.

### Deliverable

- Booking API.
- Booking models/services/resources.
- Booking feature tests.

### Acceptance criteria

- Seluruh alur customer booking berjalan di backend.
- Tidak ada kebocoran data lintas akun.

---

## PHASE 6 — Backend Admin API dan Business Rules

### Tujuan
Memberi admin kontrol atas booking, paket, dan data klien.

### Pekerjaan booking admin

1. Buat endpoint dashboard summary.
2. Buat daftar booking dengan pencarian dan filter.
3. Buat detail booking admin.
4. Buat validasi transisi status.
5. Buat endpoint perubahan status.
6. Catat semua status log.
7. Wajibkan catatan alasan untuk pembatalan dari status `confirmed`.
8. Terapkan pemeriksaan konflik tanggal sebelum konfirmasi.
9. Terapkan transaction dan locking yang sesuai pada proses konfirmasi.
10. Pisahkan catatan internal admin dari informasi customer.

### Pekerjaan paket admin

1. Buat daftar semua paket termasuk nonaktif.
2. Buat tambah paket.
3. Buat edit paket.
4. Buat pengelolaan fasilitas.
5. Buat aktif/nonaktif atau archive.
6. Validasi nilai harga, jumlah crew, dan data wajib.
7. Lindungi histori booking ketika paket diubah atau diarsipkan.

### Pekerjaan klien admin

1. Buat daftar customer.
2. Buat pencarian customer.
3. Buat detail customer.
4. Tampilkan ringkasan/riwayat booking customer.
5. Jangan tampilkan password/hash.

### Test

- Admin dapat mengakses endpoint admin.
- Customer mendapat 403 pada endpoint admin.
- Pencarian, filter, dan pagination bekerja.
- Transisi status ilegal ditolak.
- Konflik tanggal memberi 409.
- Dua permintaan konfirmasi bersamaan tidak membuat dua booking tanggal yang sama menjadi confirmed.
- Status log tersimpan lengkap.
- Paket CRUD bekerja.
- Paket terhubung booking tidak menghapus histori.
- Dashboard memakai agregasi data database.

### Deliverable

- Admin API lengkap.
- Business logic status dan konflik tanggal.
- Feature tests admin.

### Acceptance criteria

- Semua kontrol admin berjalan dari API.
- Aturan bisnis ditegakkan di backend.

---

## PHASE 7 — Flutter Foundation dan Design System

### Tujuan
Membangun kerangka Flutter yang mudah dikembangkan dan konsisten.

### Pekerjaan

1. Terapkan theme warna dan typography WASANA.
2. Buat reusable button, input, card, app bar, status badge, loading, empty, error, dan confirmation dialog.
3. Konfigurasikan Riverpod.
4. Konfigurasikan Dio dan base URL dari environment.
5. Buat interceptor token.
6. Buat secure storage service.
7. Buat API error mapper.
8. Buat GoRouter dan redirect berdasarkan auth state/role.
9. Buat formatter Rupiah dan tanggal.
10. Buat model/DTO sesuai response backend.
11. Buat struktur data/repository untuk setiap feature.
12. Siapkan asset logo/foto yang disediakan pemilik WASANA.

### Test

- Flutter analyze lulus tanpa error.
- Router dapat mengarahkan berdasarkan role.
- Token dapat disimpan dan dibaca secara aman.
- API client menambahkan Authorization header ketika diperlukan.
- Error HTTP dipetakan menjadi state UI.
- Theme tampil konsisten.

### Deliverable

- Flutter foundation.
- Design system.
- API client.
- Auth/session provider.

### Acceptance criteria

- Aplikasi dapat menjalankan shell dasar.
- Navigasi dan dependency dasar berfungsi.

---

## PHASE 8 — Flutter Customer Application

### Tujuan
Membangun pengalaman calon pengantin dari melihat layanan sampai memantau booking.

### Layar yang harus dibuat

1. Splash/loading session.
2. Login.
3. Registrasi.
4. Beranda.
5. Daftar paket.
6. Detail paket.
7. Form booking.
8. Ringkasan dan konfirmasi booking.
9. Booking berhasil.
10. Daftar Booking Saya.
11. Detail booking.
12. Profil.
13. Edit profil.

### Pekerjaan

- Hubungkan seluruh layar ke API yang sesuai.
- Buat validasi form client-side sebagai UX; backend tetap menjadi validasi final.
- Tampilkan fasilitas paket dari API.
- Format harga dalam Rupiah.
- Isi otomatis nomor WhatsApp dari profil bila sesuai.
- Tampilkan dialog konfirmasi sebelum submit.
- Tampilkan kode booking dan status awal setelah berhasil.
- Tampilkan status dan timeline riwayat yang berasal dari API.
- Pastikan customer tidak bisa mengubah status.
- Buat tombol WhatsApp menggunakan deep link yang telah di-encode.
- Tangani loading, empty, error, retry, dan koneksi terputus.

### Test

- Widget tests untuk komponen penting.
- Form validation tests.
- Auth/navigation tests.
- Repository/provider tests dengan mock API.
- Manual test alur booking end-to-end pada emulator/perangkat.

### Deliverable

- Customer application yang berfungsi.
- Test Flutter customer.

### Acceptance criteria

- Customer dapat login, melihat paket, membuat booking, dan melihat booking miliknya.
- Data berasal dari backend.
- Tidak ada fitur inti yang hanya berupa UI dummy.

---

## PHASE 9 — Flutter Admin Application

### Tujuan
Membangun alat kerja admin WASANA dalam aplikasi mobile yang sama.

### Layar yang harus dibuat

1. Dashboard admin.
2. Daftar booking.
3. Filter dan pencarian booking.
4. Detail booking.
5. Dialog perubahan status.
6. Form catatan internal.
7. Daftar paket.
8. Tambah/edit paket.
9. Pengelolaan fasilitas paket.
10. Daftar klien.
11. Detail klien dan riwayat booking.
12. Profil admin.

### Pekerjaan

- Tampilkan dashboard dari agregasi API.
- Tampilkan status dalam badge konsisten.
- Tampilkan pencarian dan filter.
- Buat pagination/infinite loading yang stabil.
- Tampilkan detail customer dan paket snapshot.
- Konfirmasi perubahan status.
- Tangani konflik tanggal HTTP 409 dengan pesan yang jelas.
- Validasi form paket.
- Setelah CRUD sukses, refresh data yang relevan.
- Tombol WhatsApp membuka chat dengan nomor klien setelah ditekan.
- Tidak ada menu yang mengarah ke halaman kosong.

### Test

- Admin route guard.
- CRUD paket melalui API.
- Booking search/filter.
- Perubahan status.
- Konflik tanggal.
- Error state ketika API gagal.
- Widget tests untuk form dan komponen utama.

### Deliverable

- Admin application yang berfungsi.
- Test Flutter admin.

### Acceptance criteria

- Admin dapat mengelola booking dan paket dari mobile.
- Customer tidak dapat masuk ke layar atau endpoint admin.

---

## PHASE 10 — Integrasi End-to-End dan Quality Assurance

### Tujuan
Memastikan seluruh aplikasi bekerja bersama, bukan hanya lulus secara terpisah.

### Skenario end-to-end wajib

**Skenario A — Customer baru**

1. Customer registrasi.
2. Customer login.
3. Customer melihat paket aktif.
4. Customer membuka detail paket.
5. Customer membuat booking dengan data valid.
6. Backend menyimpan booking dan snapshot paket.
7. Customer melihat kode dan status booking.

**Skenario B — Admin memproses booking**

1. Admin login.
2. Admin melihat dashboard.
3. Booking baru tampil di daftar.
4. Admin membuka detail booking.
5. Admin mengubah status menjadi contacted/negotiation.
6. Log perubahan tersimpan.
7. Customer refresh Booking Saya dan melihat status terkini.

**Skenario C — Konfirmasi dan konflik tanggal**

1. Admin mengonfirmasi booking pertama.
2. Booking menjadi confirmed.
3. Admin mencoba mengonfirmasi booking kedua pada tanggal yang sama.
4. Backend mengembalikan conflict 409.
5. Booking kedua tidak berubah menjadi confirmed.
6. Admin menerima pesan yang jelas.

**Skenario D — Update paket**

1. Admin mengubah harga paket.
2. Paket baru tampil dengan harga baru.
3. Booking lama tetap menampilkan harga snapshot sebelumnya.

**Skenario E — Batas akses**

1. Customer A mencoba membaca booking Customer B.
2. Backend menolak akses.
3. Customer mencoba endpoint admin.
4. Backend mengembalikan 403.

### QA tambahan

- Uji ukuran layar kecil dan besar.
- Uji orientasi portrait.
- Uji keyboard tidak menutupi form.
- Uji koneksi lambat/terputus.
- Uji token expired.
- Uji aplikasi ditutup dan dibuka lagi.
- Uji validasi tanggal dan nomor telepon.
- Uji file/gambar jika upload diimplementasikan.
- Uji format mata uang dan tanggal.
- Uji aksesibilitas dasar: ukuran teks, kontras, label input.

### Deliverable

- `docs/testing.md`.
- Test suite backend dan Flutter.
- Daftar bug dan hasil perbaikannya.
- Bukti pengujian berupa log/screenshot bila tersedia.

### Acceptance criteria

- Skenario end-to-end utama lulus.
- Tidak ada bug blocker/critical terbuka.
- Test tidak dilewati atau dimatikan hanya agar pipeline hijau.

---

## PHASE 11 — Security, Performance, dan Production Readiness

### Tujuan
Mempersiapkan aplikasi untuk penggunaan nyata.

### Security checklist

- Authentication dan authorization diuji.
- Customer data isolation diuji.
- Rate limiting aktif untuk login/registrasi.
- Input divalidasi di backend.
- SQL injection dicegah melalui Eloquent/query binding.
- Output dan file upload ditangani secara aman.
- Secret hanya melalui environment variables/secret manager.
- `.env` tidak masuk version control.
- CORS dibatasi sesuai kebutuhan.
- HTTPS digunakan production.
- Debug mode dimatikan production.
- Error response production tidak membocorkan stack trace.
- Log tidak berisi token/password.
- Backup database dibuat dan prosedur restore didokumentasikan.

### Performance checklist

- Pagination untuk daftar.
- Eager loading untuk menghindari N+1.
- Ukuran gambar dioptimalkan.
- Gambar menggunakan placeholder/loading yang sesuai.
- Query dashboard diperiksa.
- Tidak melakukan request berulang tanpa kebutuhan.
- Cache hanya diterapkan bila aman dan konsisten.

### Operational checklist

- Konfigurasi production terpisah dari development.
- Base URL API production menggunakan HTTPS.
- File storage dan permission server benar.
- Database backup terjadwal oleh operator hosting bila tersedia.
- Logging dan monitoring dasar tersedia.
- Ada akun admin awal yang dikelola secara aman.

### Deliverable

- Security review checklist.
- Performance review singkat.
- `docs/deployment.md`.

### Acceptance criteria

- Tidak ada secret di repository.
- Tidak ada akses lintas customer.
- Konfigurasi production tidak memakai debug.
- Backup/restore dijelaskan.

---

## PHASE 12 — Deployment Backend

### Tujuan
Menyediakan Laravel API yang dapat diakses aplikasi mobile melalui internet.

### Pekerjaan

1. Pilih server/hosting sesuai kebutuhan pemilik proyek.
2. Siapkan domain atau subdomain API.
3. Siapkan PHP extension, Composer, web server, dan MySQL yang kompatibel.
4. Deploy source backend melalui metode yang aman.
5. Buat production `.env` di server tanpa memasukkannya ke Git.
6. Atur `APP_ENV=production` dan `APP_DEBUG=false`.
7. Atur `APP_KEY` secara aman.
8. Atur database credentials.
9. Jalankan migration dengan prosedur deployment yang aman.
10. Jalankan seeder hanya untuk data yang memang diperlukan dan aman.
11. Buat akun admin awal secara aman.
12. Atur storage link dan permission.
13. Aktifkan HTTPS.
14. Atur CORS dan rate limiting sesuai domain aplikasi/API.
15. Uji endpoint health/basic API.
16. Uji login dan booking pada server production/staging.
17. Dokumentasikan rollback dan backup.

### Catatan

- Jangan menjalankan operasi destruktif seperti `migrate:fresh` di production.
- Jangan membuka database MySQL ke publik jika tidak diperlukan.
- Jangan menaruh file backup database pada folder publik web.
- Jangan menyimpan credential deployment di source code.

### Deliverable

- Backend staging/production yang dapat diakses.
- Konfigurasi deployment terdokumentasi.
- Hasil smoke test API.

### Acceptance criteria

- API dapat diakses melalui HTTPS.
- Database production terhubung.
- Login dan alur booking dasar berjalan.

---

## PHASE 13 — Android Build, Signing, dan Release Candidate

### Tujuan
Menghasilkan APK untuk pengujian dan AAB untuk distribusi melalui Google Play bila diminta.

### Pekerjaan

1. Periksa Android application ID/package name dan sepakati nilai final dengan pemilik proyek.
2. Atur app name `WASANA`.
3. Siapkan app icon dan splash screen dari asset resmi.
4. Atur version name dan version code.
5. Konfigurasikan production API URL.
6. Siapkan signing key release secara aman.
7. Simpan signing credential di luar repository atau secret management.
8. Build debug APK untuk internal testing.
9. Build release APK untuk pengujian distribusi langsung bila diperlukan.
10. Build Android App Bundle (`.aab`) untuk Google Play.
11. Install dan uji pada perangkat Android fisik.
12. Periksa permission aplikasi dan hapus permission yang tidak diperlukan.
13. Pastikan tidak ada debug banner/log sensitif di release.
14. Dokumentasikan build command dan lokasi output.

### Validasi

- Login customer/admin.
- Fetch paket.
- Booking baru.
- Daftar booking.
- Update status admin.
- WhatsApp deep link.
- API production HTTPS.

### Deliverable

- APK pengujian.
- AAB release candidate jika environment mendukung.
- `docs/build-android.md`.

### Acceptance criteria

- APK terpasang dan berjalan di perangkat Android.
- Alur utama dapat diuji menggunakan backend staging/production.
- Signing key tidak masuk Git.

---

## PHASE 14 — iOS Build dan App Store Preparation

### Tujuan
Menyiapkan aplikasi iOS dan prosedur distribusi melalui TestFlight/App Store jika perangkat dan akun yang dibutuhkan tersedia.

### Prasyarat

- macOS yang didukung versi Xcode yang digunakan.
- Xcode dan iOS SDK yang kompatibel dengan persyaratan distribusi Apple saat build dilakukan.
- Apple Developer account untuk distribusi TestFlight/App Store.
- Bundle Identifier final.
- Signing certificate dan provisioning profile.

### Pekerjaan

1. Periksa environment macOS/Xcode/CocoaPods.
2. Periksa konfigurasi iOS project.
3. Atur Bundle Identifier dengan persetujuan pemilik proyek.
4. Atur display name `WASANA`.
5. Siapkan app icon, launch screen, permission descriptions bila diperlukan.
6. Konfigurasikan production API URL.
7. Atur signing melalui Xcode/automatic signing sesuai akun.
8. Build iOS simulator untuk smoke test.
9. Build archive untuk perangkat/distribusi jika tersedia.
10. Uji login, paket, booking, status, dan WhatsApp pada iPhone.
11. Siapkan metadata aplikasi, privacy information, screenshot, dan kebijakan privasi yang benar.
12. Jangan mengirim aplikasi ke App Store tanpa persetujuan pemilik proyek.

### Jika environment tidak memenuhi syarat

- Jangan mengklaim build iOS selesai.
- Selesaikan semua konfigurasi source code yang dapat dikerjakan.
- Dokumentasikan versi Xcode/macOS yang diperlukan berdasarkan persyaratan resmi yang berlaku saat pengerjaan.
- Siapkan instruksi agar pemilik proyek/developer dapat menjalankan build pada Mac yang kompatibel atau layanan build macOS.

### Deliverable

- Konfigurasi iOS.
- Build simulator/archive jika tersedia.
- `docs/build-ios.md`.

### Acceptance criteria

- Source code iOS siap.
- Build iOS diuji jika environment tersedia.
- Blocker signing/account/device didokumentasikan secara jujur.

---

## PHASE 15 — Final Review, Handover, dan Definition of Done

### Tujuan
Memastikan proyek dapat dipelihara dan dijalankan oleh pemilik proyek atau developer lain.

### Final review

- Periksa seluruh fitur MVP.
- Periksa semua menu dan tombol.
- Periksa semua endpoint yang dipakai aplikasi.
- Periksa semua role dan authorization.
- Periksa seluruh migration dan seeder.
- Jalankan formatter, analyzer, dan test final.
- Periksa dependency yang deprecated atau rentan bila tool tersedia.
- Periksa tidak ada secret, file build besar, atau data pribadi di repository.
- Periksa dokumentasi dan instruksi setup.
- Periksa backup dan prosedur restore.

### File serah terima

Pastikan tersedia:

- `AGENTS.md`
- `README.md`
- `docs/architecture.md`
- `docs/database.md`
- `docs/api.md`
- `docs/development.md`
- `docs/testing.md`
- `docs/deployment.md`
- `docs/build-android.md`
- `docs/build-ios.md`
- `docs/progress.md`
- `.env.example` pada backend

### Definition of Done MVP

MVP hanya dinyatakan selesai apabila:

1. Flutter app dapat dijalankan pada Android.
2. Backend Laravel berjalan dan terhubung ke MySQL.
3. Customer dapat registrasi dan login.
4. Admin dapat login dengan akun yang dibuat secara aman.
5. Navigasi dan hak akses berdasarkan role berjalan.
6. Customer dapat melihat paket aktif dari database.
7. Customer dapat membuat booking.
8. Kode booking unik dan snapshot harga/fasilitas tersimpan.
9. Customer hanya dapat melihat booking miliknya.
10. Admin dapat melihat, mencari, dan memfilter booking.
11. Admin dapat mengubah status booking sesuai aturan.
12. Log perubahan status tersimpan.
13. Konflik tanggal diperiksa backend sebelum konfirmasi.
14. Admin dapat mengelola paket dan fasilitas.
15. Admin dapat melihat data klien.
16. Tombol WhatsApp bekerja dengan tindakan pengguna.
17. Loading, empty, error, dan success state tersedia.
18. Test kritis backend dan Flutter lulus.
19. Tidak ada bug critical/blocker terbuka.
20. Dokumentasi instalasi, build, deployment, dan handover tersedia.
21. Keterbatasan build iOS, jika ada, dinyatakan dengan jujur.

### Laporan final agent

Saat semua fase selesai atau pekerjaan berhenti karena blocker, buat laporan akhir dengan format:

```text
WASANA MOBILE — FINAL DELIVERY REPORT

1. Status proyek:
   - Completed / Partially completed / Blocked

2. Fase selesai:
   - Daftar fase dan ringkasan hasil

3. Fitur yang berfungsi:
   - Customer
   - Admin
   - Backend/API
   - Database

4. Test:
   - Perintah yang dijalankan
   - Jumlah test lulus/gagal
   - Test yang belum dapat dijalankan

5. Build:
   - Android APK/AAB dan lokasi output jika tersedia
   - iOS build/archive dan lokasi output jika tersedia

6. Deployment:
   - Status backend
   - URL environment jika aman untuk dibagikan

7. Dokumentasi:
   - Daftar file dokumentasi

8. Blocker dan risiko:
   - Hal yang belum selesai dan alasannya

9. Langkah berikutnya:
   - Tindakan konkret yang dibutuhkan
```

Jangan menyebut proyek `Completed` jika ada bagian Definition of Done yang belum terpenuhi. Gunakan `Partially completed` atau `Blocked` dan jelaskan dengan spesifik.

---

## 12. Perintah Validasi yang Umum

Sesuaikan perintah dengan versi tool dan struktur aktual. Jangan mengasumsikan perintah berhasil sebelum melihat exit code/output.

### Flutter

```bash
cd mobile
flutter pub get
 dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter run
```

Jika command formatting perlu memperbaiki file, jalankan `dart format .` lalu ulangi analyzer dan test.

Build Android:

```bash
flutter build apk --release
flutter build appbundle --release
```

Build iOS pada macOS yang kompatibel:

```bash
flutter build ios --release
```

Archive/distribution iOS dapat memerlukan pengaturan signing melalui Xcode.

### Laravel

```bash
cd backend
composer install
php artisan key:generate
php artisan migrate
php artisan db:seed
php artisan route:list --path=api
php artisan test
```

Jangan menjalankan `key:generate`, migration destruktif, atau seeder produksi tanpa memahami environment dan dampaknya. `php artisan migrate:fresh` hanya boleh digunakan pada database development/test yang memang aman untuk dihapus.

### Pemeriksaan tambahan

- Gunakan formatter/analyzer PHP yang tersedia bila sudah dikonfigurasi.
- Jalankan test feature/backend setelah perubahan business logic.
- Jalankan test mobile setelah perubahan UI/state/repository.
- Periksa Git diff sebelum menyelesaikan tugas.
- Jangan commit file `.env`, credential, keystore, certificate, atau file pribadi.

---

## 13. Dokumentasi yang Wajib Dipelihara

### `README.md`

Memuat:

- Ringkasan WASANA Mobile.
- Fitur MVP.
- Teknologi.
- Struktur repository.
- Prasyarat.
- Cara setup backend.
- Cara setup mobile.
- Cara menjalankan test.
- Cara menjalankan aplikasi.
- Link menuju dokumen detail.

### `docs/architecture.md`

Memuat:

- Diagram arsitektur.
- Alur Flutter-Laravel-MySQL.
- Pembagian tanggung jawab.
- Strategi autentikasi dan role.

### `docs/database.md`

Memuat:

- Daftar tabel.
- Field utama.
- Foreign key dan index.
- Relasi/ERD.
- Aturan snapshot dan histori.

### `docs/api.md`

Memuat:

- Base URL.
- Auth.
- Endpoint.
- Request/response.
- Validation rules.
- Error codes.
- Pagination/filter.

### `docs/development.md`

Memuat:

- Versi tool aktual.
- Prasyarat.
- Setup lokal.
- Konfigurasi environment.
- Cara menjalankan backend dan Flutter.
- Troubleshooting umum.

### `docs/testing.md`

Memuat:

- Test plan.
- Skenario.
- Perintah test.
- Hasil aktual.
- Bug yang diketahui.

### `docs/deployment.md`

Memuat:

- Prasyarat server.
- Environment production.
- Deployment steps.
- HTTPS, storage, permission.
- Backup dan restore.
- Rollback.

### `docs/build-android.md` dan `docs/build-ios.md`

Memuat:

- Prasyarat build.
- Konfigurasi identifier.
- Konfigurasi API.
- Signing.
- Perintah build.
- Lokasi artifact.
- Troubleshooting.

### `docs/progress.md`

Memuat status fase dan hasil pekerjaan terbaru.

---

## 14. Instruksi Saat Memulai Sesi Agent Baru

Pada awal setiap sesi:

1. Baca seluruh `AGENTS.md`.
2. Baca `docs/progress.md` jika sudah ada.
3. Periksa repository dan Git status.
4. Periksa fase terakhir yang diselesaikan.
5. Periksa test terakhir dan blocker yang tercatat.
6. Jangan mengulang pekerjaan yang telah selesai tanpa alasan.
7. Lanjutkan fase berikutnya yang belum selesai.
8. Jika pemilik proyek meminta fitur tertentu, pastikan fitur tersebut tidak bertentangan dengan aturan bisnis dan scope MVP.

### Prompt eksekusi awal

Saat repository baru disiapkan, mulai dengan instruksi berikut:

```text
Baca AGENTS.md sampai selesai. Lakukan PHASE 0 — Discovery, Audit Repository, dan Technical Plan.
Jangan langsung membuat seluruh aplikasi sekaligus. Periksa environment dan struktur repository terlebih dahulu.
Setelah pemeriksaan, buat docs/progress.md dan docs/development.md, lalu laporkan kondisi environment, keputusan teknis, blocker, dan rencana PHASE 1.
Jangan menghapus atau menimpa file existing.
```

### Prompt melanjutkan pekerjaan

Untuk sesi berikutnya:

```text
Baca AGENTS.md dan docs/progress.md. Periksa repository serta hasil pekerjaan sebelumnya.
Lanjutkan dari fase pertama yang belum selesai. Implementasikan fase tersebut sampai acceptance criteria terpenuhi, jalankan test yang relevan, perbarui dokumentasi dan docs/progress.md, lalu laporkan hasil serta sisa pekerjaan.
Jangan mengulang pekerjaan yang sudah selesai tanpa alasan teknis.
```

---

## 15. Prinsip Akhir Proyek

Bangun WASANA Mobile sebagai aplikasi Wedding Organizer yang **sederhana, elegan, aman, stabil, dan benar-benar dapat digunakan**.

Prioritas tertinggi:

1. Pengalaman calon pengantin yang mudah.
2. Pengelolaan booking yang jelas bagi admin.
3. Data yang akurat dan aman.
4. Pencegahan double booking.
5. Sinkronisasi Flutter, Laravel, dan MySQL.
6. Dokumentasi dan pemeliharaan yang mudah.

Jangan menambahkan kompleksitas sebelum kebutuhan nyata muncul. Jangan mengklaim pekerjaan selesai tanpa pengujian. Kerjakan dari **PHASE 0** sampai **PHASE 15**, dan nyatakan hasil akhir secara jujur berdasarkan Definition of Done.
