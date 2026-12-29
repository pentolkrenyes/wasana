# WASANA Mobile

Aplikasi mobile resmi **WASANA Wedding Organizer** untuk membantu calon pengantin mengenal layanan, memilih paket pernikahan, dan melakukan pemesanan, sekaligus membantu admin mengelola booking, paket, dan data klien.

> *"Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami."*

---

## Ringkasan Fitur MVP

### Calon Pengantin (`customer`)
- Melihat profil usaha, paket layanan (Aruna, Maheswara, Paramita), dan galeri WASANA.
- Registrasi akun dan login aman dengan token.
- Membuat booking acara dan menerima kode booking unik.
- Memantau daftar dan status booking milik sendiri.
- Menghubungi admin WASANA melalui tombol WhatsApp (`0858 6975 7356`).

### Admin (`admin`)
- Melihat ringkasan dashboard.
- Mengelola, mencari, memfilter, dan memperbarui status booking beserta log riwayat dan pengecekan konflik tanggal.
- Mengelola paket layanan dan fasilitas.
- Melihat daftar dan riwayat booking klien.

---

## Teknologi

- **Mobile:** Flutter (`3.50.4`), Dart (`3.14.4`), Material 3, Riverpod, GoRouter, Dio, Flutter Secure Storage
- **Backend:** Laravel (`v13.x`), PHP (`8.3.30`), Laravel Sanctum (pada fase autentikasi)
- **Database:** MySQL (`8.0.30`)
- **Zona Waktu Bisnis:** `Asia/Jakarta`

---

## Struktur Repository

```text
wasana app/
├── AGENTS.md           # Panduan utama arsitektur & implementasi bertahap
├── README.md           # Ringkasan & panduan setup cepat
├── .gitignore          # Aturan ignore Flutter, Laravel, .env, dan signing key
├── docs/               # Dokumentasi teknis & pelacakan progres fase
├── backend/            # Laravel REST API (/api/v1)
└── mobile/             # Flutter Mobile Application (Android & iOS)
```

---

## Prasyarat

- PHP `8.3+` (dengan ekstensi `pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json`, `bcmath`, `fileinfo`, `curl`, `zip`, `intl`)
- Composer `2.x`
- MySQL `8.0+` (misalnya melalui Laragon pada Windows)
- Flutter SDK `3.50+` & Dart `3.14+`
- Android SDK (`36.0.0`) untuk build/pengujian Android
- macOS + Xcode + CocoaPods untuk build iOS (lihat [docs/build-ios.md](docs/build-ios.md) pada fase build)

---

## Setup Backend (Lokal)

1. Pastikan MySQL aktif dan buat database `wasana` (serta `wasana_test` untuk pengujian):
   ```sql
   CREATE DATABASE IF NOT EXISTS wasana CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   CREATE DATABASE IF NOT EXISTS wasana_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
2. Masuk ke folder `backend/`, salin `.env.example` menjadi `.env`, dan atur credential database lokal:
   ```bash
   cd backend
   composer install
   cp .env.example .env
   php artisan key:generate
   ```
3. Jalankan server API lokal:
   ```bash
   php artisan serve --host=0.0.0.0 --port=8000
   ```
4. Cek endpoint health API:
   `GET http://127.0.0.1:8000/api/v1/health`

---

## Setup Mobile (Flutter)

1. Masuk ke folder `mobile/` dan ambil dependency:
   ```bash
   cd mobile
   flutter pub get
   ```
2. Jalankan aplikasi dengan konfigurasi environment:
   ```bash
   # Android Emulator (default dev mengarah ke 10.0.2.2:8000/api/v1)
   flutter run

   # Perangkat fisik di jaringan lokal yang sama
   flutter run --dart-define=API_BASE_URL=http://<IP-LAN-KOMPUTER>:8000/api/v1
   ```

---

## Menjalankan Pemeriksaan & Test

### Backend
```bash
cd backend
php artisan route:list --path=api
php artisan test
```

### Mobile
```bash
cd mobile
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

---

## Dokumentasi Detail

- [AGENTS.md](AGENTS.md) — Spesifikasi arsitektur, kontrak API, aturan bisnis, dan fase MVP
- [docs/environment-audit.md](docs/environment-audit.md) — Audit environment lokal
- [docs/development.md](docs/development.md) — Panduan setup lokal, konfigurasi, dan technical plan
- [docs/database.md](docs/database.md) — Desain database, ERD, relasi, dan aturan snapshot
- [docs/api.md](docs/api.md) — Kontrak REST API `/api/v1`
- [docs/booking-workflow.md](docs/booking-workflow.md) — Alur booking, idempotency, transisi status, dan penguncian double booking
- [docs/authentication.md](docs/authentication.md) — Arsitektur Laravel Sanctum, token lifecycle, dan role guard
- [docs/security.md](docs/security.md) — Kontrol keamanan backend
- [docs/progress.md](docs/progress.md) — Status progres fase implementasi
