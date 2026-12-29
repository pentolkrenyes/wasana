# Mobile Customer Application — WASANA Mobile

Dokumen ini menjelaskan arsitektur modul, alur layar, sumber data API, integrasi WhatsApp, serta panduan pengoperasian aplikasi **Customer / Calon Pengantin** pada **WASANA Mobile** (PHASE 8).

---

## 1. Ringkasan Layar Customer

| Layar | Rute | Akses | Endpoint API Terintegrasi |
|---|---|---|---|
| Splash | `/splash` | Publik | `GET /api/v1/profile` (verifikasi sesi tersimpan) |
| Welcome | `/welcome` | Publik (Guest) | — |
| Login | `/login` | Publik (Guest) | `POST /api/v1/login`, `GET /api/v1/profile` |
| Register | `/register` | Publik (Guest) | `POST /api/v1/register` |
| Beranda | `/home` | Publik & Customer | `GET /api/v1/settings`, `/packages`, `/gallery` |
| Daftar Paket | `/packages` | Publik & Customer | `GET /api/v1/packages` |
| Detail Paket | `/packages/:id` | Publik & Customer | `GET /api/v1/packages/{id}` |
| Galeri | `/gallery` | Publik & Customer | `GET /api/v1/gallery` |
| Kontak WASANA | `/contact` | Publik & Customer | `GET /api/v1/settings` |
| Form Booking | `/bookings/create` | Customer | `GET /api/v1/packages` |
| Ringkasan Booking | `/bookings/summary` | Customer | `POST /api/v1/bookings` |
| Booking Berhasil | `/bookings/success` | Customer | Output respons `POST /api/v1/bookings` |
| Booking Saya | `/my-bookings` | Customer | `GET /api/v1/my-bookings` |
| Detail Booking | `/my-bookings/:id` | Customer | `GET /api/v1/my-bookings/{id}` |
| Profil | `/profile` | Customer | `GET /api/v1/profile`, `POST /api/v1/logout` |
| Edit Profil | `/profile/edit` | Customer | `PUT /api/v1/profile` |
| Ubah Password | `/profile/change-password` | Customer | `POST /api/v1/change-password` |

---

## 2. Pengambilan Data Paket & Galeri

### 2.1 Paket Layanan (`PackagesNotifier` & `packageDetailProvider`)
- Seluruh daftar paket dimuat langsung dari `GET /api/v1/packages` (tidak menanam harga/fasilitas permanen di kode Flutter).
- Harga dikirim sebagai integer Rupiah dan diformat melalui `CurrencyFormatter.formatRupiah(...)` (`Rp1.500.000`, `Rp2.000.000`, `Rp2.500.000`).
- Halaman Detail Paket (`PackageDetailScreen`) selalu mengambil data terbaru dari `GET /api/v1/packages/{id}` dan menampilkan seluruh daftar fasilitas tanpa pemotongan (`features`).
- Apabila API mengembalikan `404` atau `isActive == false`, aplikasi menampilkan status *"Paket Tidak Tersedia"* dan menonaktifkan opsi booking.

### 2.2 Galeri (`GalleryNotifier` & `GalleryScreen`)
- Mendukung pagination (`page`, `per_page=12`, tombol *Muat Lebih Banyak*) dan filter kategori (`ChoiceChip`) melalui `GET /api/v1/gallery`.
- Aplikasi memeriksa `isPlaceholder` dan `placeholderNote` dari backend secara ketat: aset placeholder tidak pernah diklaim sebagai foto dokumentasi asli WASANA, baik pada grid maupun modal lightbox.

---

## 3. Pengaturan Publik & Integrasi WhatsApp

- Informasi bisnis, tagline, jam operasional, sosial media, dan nomor WhatsApp resmi dimuat dari `GET /api/v1/settings`.
- Apabila offline/fallback, nomor WhatsApp resmi memakai konfigurasi terpusat `AppConstants.whatsappNumber` (`6285869757356` / tampilan `0858 6975 7356`).
- Pembukaan chat menggunakan `WhatsAppLauncher` berbasis `url_launcher` (`https://wa.me/<nomor>?text=<encoded>`) untuk 4 skenario:
  1. Konsultasi umum dari Beranda / Kontak.
  2. Konsultasi paket dari Detail Paket.
  3. Menghubungi admin dari halaman Booking Berhasil (menyertakan kode booking & paket).
  4. Menanyakan perkembangan status dari halaman Detail Booking.
- Tidak ada pengiriman pesan WhatsApp otomatis di latar belakang.

---

## 4. State Loading, Empty, Error, & Retry

- Seluruh layar berbasis data dilengkapi indikator loading / skeleton, `EmptyState`, dan `ErrorState` berbahasa Indonesia dengan tombol *Coba Lagi* maupun pull-to-refresh (`RefreshIndicator`).
- Provider asinkron memakai strategi `retry: _noAutoRetry` agar error HTTP (`404`, `409`, `422`, `500`) segera tampil ramah ke pengguna tanpa auto-retry tersembunyi yang membebani UI atau menduplikasi permintaan.
