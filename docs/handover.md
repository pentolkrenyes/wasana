# Dokumen Serah Terima Teknis (Handover) — WASANA Mobile

Dokumen serah terima operasional dan pengembangan untuk **WASANA Mobile (Wedding Organizer Management System)** berdasarkan kondisi terverifikasi pada **PHASE 15**.

> [!CAUTION]
> Dokumen ini sengaja **tidak memuat** nilai credential rahasia (password server, password database, `APP_KEY`, password keystore Android, token GitHub, atau kredensial cPanel). Seluruh credential dikelola secara privat oleh pemilik proyek di luar repository.

---

## 1. Ringkasan WASANA Mobile

**WASANA Mobile** adalah sistem manajemen pemesanan layanan pernikahan untuk **WASANA Wedding Organizer** (*"Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami."*) dengan zona waktu bisnis **`Asia/Jakarta`** dan kontak resmi WhatsApp **`0858 6975 7356`** (`6285869757356`).

- **Kemampuan Customer (`customer`):** Menjelajahi beranda, paket layanan (`Aruna`, `Maheswara`, `Paramita`, dan paket aktif lain dari database), galeri, registrasi & login, membuat booking dengan snapshot harga/fasilitas serta kode `WSN-...`, memantau daftar & timeline status booking milik sendiri, mengelola profil/password, dan menghubungi admin lewat deep link WhatsApp manual.
- **Kemampuan Admin (`admin`):** Melihat 11 KPI dashboard dari MySQL secara real-time, mencari/memfilter seluruh booking, mengubah status sesuai transisi sah disertai catatan internal dan proteksi bentrok tanggal (`409 Conflict`), mengelola paket & upload foto `<= 5 MB` (plus arsip aman), melihat daftar & detail riwayat klien (read-only), serta mengelola profil admin.
- **Di luar cakupan MVP (sesuai `AGENTS.md`):** Payment gateway otomatis, akuntansi/invoice PDF otomatis, manajemen crew/vendor detail, rundown/checklist acara, chat internal, tanda tangan kontrak digital, push notification, WhatsApp Business API otomatis, serta multi-tenant/multi-cabang.

---

## 2. Arsitektur Aplikasi

Penjelasan arsitektur menyeluruh tersedia di [architecture.md](architecture.md) dan struktur detail Flutter di [mobile-architecture.md](mobile-architecture.md):

- **Pola Mobile:** Feature-first architecture (`splash`, `welcome`, `auth`, `customer/*`, `admin/*`, `core/`, `shared/`), state management Riverpod, navigasi deklaratif GoRouter dengan role-based redirect & riwayat tombol kembali Android 16 ([shell_back_navigation_scope.dart](../mobile/lib/shared/widgets/shell_back_navigation_scope.dart)).
- **Pola Backend:** REST API Laravel `/api/v1` (29 route aktif), `FormRequest` validation, Service Layer transaksi database (`BookingService`, `AdminPackageService`, `AdminDashboardService`, `AdminClientService`, `AuthService`), `API Resources`, serta `ApiResponse` JSON envelope konsisten.

---

## 3. Tech Stack Terverifikasi

| Lapisan | Teknologi & Versi Terverifikasi |
|---|---|
| Mobile Framework | Flutter `3.50.4` (`stable`), Dart `3.14.4` |
| State, Routing, HTTP, Storage | `flutter_riverpod ^3.5.0`, `go_router ^18.2.1`, `dio ^5.12.0`, `flutter_secure_storage ^11.2.0`, `package_info_plus ^10.2.2`, `intl ^0.20.3`, `url_launcher ^6.3.3`, `image_picker ^1.2.4` |
| Backend | Laravel Framework `v13.49.0`, PHP `8.3` (`8.3.30` lokal, `8.3.38` server AnymHost), Laravel Sanctum `v4.5.0` |
| Database | MySQL `8.0.30` (lokal/dev & `wasana_test`), MySQL/MariaDB cPanel (production) |
| Hosting Backend | AnymHost Laravel Hosting Paket Competent (cPanel, LiteSpeed Enterprise, SSL, JetBackup) |
| Testing & QA | PHPUnit `12.5.51`, Laravel Pint `v1.33.0`, `flutter_test`, `integration_test`, `mocktail ^1.0.5`, `flutter_lints ^6.0.0` |

---

## 4. Struktur Repository

```text
wasana app/
├── AGENTS.md                         # Mandat kerja, arsitektur, dan aturan bisnis MVP
├── README.md                         # Ringkasan & panduan quick-start
├── .gitignore                        # Pengecualian .env, keystore, IPA/APK, & backup SQL
├── docs/                             # Dokumentasi proyek, QA, handover, & roadmap
│   ├── architecture.md               # Arsitektur end-to-end Flutter-Laravel-MySQL
│   ├── database.md                   # Skema database & ERD
│   ├── api.md                        # Kontrak REST API /api/v1
│   ├── authentication.md             # Spesifikasi autentikasi & otorisasi Sanctum
│   ├── booking-workflow.md           # Aturan transaksi, idempotency, & transisi status
│   ├── development.md                # Setup lokal & technical plan
│   ├── testing.md                    # Panduan test suite & laporan E2E
│   ├── security.md / security-review.md
│   ├── performance-review.md
│   ├── deployment.md / anymhost-setup.md / anymhost-deployment.md
│   ├── build-android.md / build-ios.md / branding-and-splash.md
│   ├── handover.md                   # Dokumen serah terima ini
│   ├── distribution-roadmap.md       # Roadmap publikasi & pembaruan (PHASE 16)
│   └── progress.md                   # Catatan status progres fase 0 - 15
├── backend/                          # Source code Laravel 13 REST API
└── mobile/                           # Source code Flutter (Android & iOS)
```

---

## 5. Instalasi Development

Detail prasyarat dan audit alat tersedia di [environment-audit.md](environment-audit.md) dan [development.md](development.md):

- **Backend:** PHP `8.3+` (dengan `pdo_mysql`, `mbstring`, `openssl`, `fileinfo`, `json`, `ctype`, `tokenizer`, `xml`, `intl`), Composer `2.x`, MySQL `8.0+` (Laragon pada Windows).
- **Mobile:** Flutter SDK `3.50.4`, Dart `3.14.4`, Android SDK (`compileSdk 36`, `targetSdk 36`, `minSdk 24`, NDK `28.2.13676358`), JDK 17+, dan (khusus build iOS) macOS Sequoia `15.6+` + Xcode `26+`.

---

## 6. Cara Menjalankan Backend

```powershell
# 1. Nyalakan MySQL (Laragon -> Start All) dan siapkan DB wasana & wasana_test
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan storage:link
php artisan migrate
php artisan db:seed
php artisan wasana:create-admin
php artisan serve --host=0.0.0.0 --port=8000
```

Verifikasi dengan `GET http://127.0.0.1:8000/api/v1/health`.

---

## 7. Cara Menjalankan Flutter

```powershell
cd mobile
flutter pub get

# Default tanpa --dart-define: langsung mengarah ke https://api.wasana.web.id/api/v1
flutter run

# Override ke backend lokal (contoh Android Emulator Laravel artisan serve)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

---

## 8. Konfigurasi API

Konfigurasi URL berpusat di [app_config.dart](../mobile/lib/core/config/app_config.dart):

- **Production:** `--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id` -> otomatis dinormalisasi ke `https://api.wasana.web.id/api/v1` tanpa duplikasi `/api/v1`.
- **Keamanan:** Mode `production` dan build `--release` wajib HTTPS dan melempar `StateError` jika URL kosong atau memakai `http://`. Kontrak lengkap seluruh 29 endpoint tercatat di [api.md](api.md).

---

## 9. Database dan Migration

Detail ERD, index, dan aturan snapshot tersedia di [database.md](database.md) dan [booking-workflow.md](booking-workflow.md):

- **Database terpisah:** `wasana` (dev lokal), `wasana_test` (testing MySQL terisolasi), dan database production server AnymHost.
- **Tabel utama:** `users`, `packages`, `package_features`, `bookings`, `booking_status_logs`, `galleries`, `app_settings`, `personal_access_tokens` (plus `cache`/`jobs` Laravel).
- **Aturan ketat:** **DILARANG** menjalankan `php artisan migrate:fresh`, `migrate:refresh`, atau `db:wipe` pada database production. Gunakan hanya `php artisan migrate --force` setelah mengambil backup terbaru.

---

## 10. User Roles & Keamanan Akses

- **`customer`:** Terdaftar lewat `POST /api/v1/register` (role dipaksa server-side). Hanya dapat mengakses data paket/galeri/settings publik serta membuat & melihat booking miliknya sendiri (`404` untuk booking orang lain, `internal_note` disembunyikan).
- **`admin`:** Hanya dibuat lewat `php artisan wasana:create-admin` di server. Berwenang penuh atas endpoint `/api/v1/admin/*` (`dashboard`, `bookings`, `packages`, `clients`).

---

## 11. Testing

```powershell
# Backend formatting & tests (SQLite :memory:)
cd backend
php vendor/bin/pint --test
php artisan test

# Flutter format, static analysis, & unit/widget tests
cd mobile
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --no-pub
flutter test --no-pub
```

Panduan pengujian MySQL `wasana_test` dan Live E2E perangkat Android (`integration_test/app_e2e_test.dart`, `integration_test/back_navigation_e2e_test.dart`) tersedia di [testing.md](testing.md).

---

## 12. Build Android

Panduan lengkap beserta verifikasi signature tersedia di [build-android.md](build-android.md):

- **Identifier & Versi:** Application ID `com.wasana.wasana_mobile`, Display Name `WASANA`, Version `1.0.1+2`.
- **Perintah build & staging rilis Direct APK (`https://api.wasana.web.id`):**
  ```powershell
  cd mobile
  flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id
  cd ..
  powershell -ExecutionPolicy Bypass -File ".\scripts\prepare-direct-apk-release.ps1" -SyncWebsiteManifest
  ```
- **Lokasi output & distribusi:** `mobile/build/app/outputs/flutter-apk/app-release.apk` (di-ignore Git) dan staging siap unggah di `%USERPROFILE%\Documents\WASANA-Releases\` untuk dipublikasikan ke `https://wasana.web.id/download/` (lihat [direct-apk-distribution.md](direct-apk-distribution.md)).

---

## 13. Signing dan Keamanan

- **Upload Keystore Android:** Tersimpan **di luar repository** (`C:\Users\USER\Documents\Alam\Kuliah\wasana-signing\wasana-upload-keystore.jks`, alias `wasana_upload`, PKCS12 RSA-2048) dan dirujuk lewat file lokal ter-ignore `mobile/android/key.properties`. Salinan backup disimpan di lokasi privat terpisah di luar repo. **Jangan pernah kehilangan atau mengganti signing key ini** agar update versi berikutnya kompatibel.
- **Kontrol Keamanan Utama:** `APP_DEBUG=false` di production, CORS whitelist (`CORS_ALLOWED_ORIGINS`), Sanctum expiration `43200` menit (30 hari), rate limiter login/register/change-password, validasi MIME & batas 5 MB upload gambar + anti path traversal, `FlutterSecureStorage`, Android release tanpa `usesCleartextTraffic`, serta iOS ATS + `ITSAppUsesNonExemptEncryption=false`. Rincian audit ada di [security.md](security.md) dan [security-review.md](security-review.md).

---

## 14. Branding

- **Logo resmi:** [wasana_icon_rounded.webp](../mobile/assets/branding/wasana_icon_rounded.webp) (`1024×1024` lossless RGBA WebP) dan foreground transparan [wasana_logo_foreground.png](../mobile/assets/branding/wasana_logo_foreground.png).
- **Palet resmi:** `#F9F4EA` (`brandCream`), `#4B2E1E` (`brandDarkBrown`), `#C9A45C` (`brandGold`).
- **Aset OS:** Launcher & adaptive icon Android (`mipmap-*`, `mipmap-anydpi-v26/ic_launcher.xml`, safe-zone `0.42`) dan 15 berkas RGB opaque AppIcon iOS (`#F9F4EA`). Detail lengkap ada di [branding-and-splash.md](branding-and-splash.md).

---

## 15. Animated Splash

- **Native Splash:** Android `LaunchTheme` + Android 12+ SplashScreen API (`values-v31/styles.xml`, `#F9F4EA`, `splash_icon_v31.png` safe-zone `0.40`) dan iOS `LaunchScreen.storyboard` (`#F9F4EA`, `LaunchImage` `220/440/660`).
- **Flutter Animated Splash ([splash_screen.dart](../mobile/lib/features/splash/presentation/splash_screen.dart)):** Latar `#F9F4EA`, transisi `FadeTransition` + `ScaleTransition` logo resmi, 3 loading dots animasi (`#4B2E1E` & `#C9A45C`), pemulihan sesi aman anti infinite loading.

---

## 16. Deployment Backend

Backend production aktif di **`https://api.wasana.web.id`** pada AnymHost Laravel Hosting (Paket Competent, PHP `8.3.38`, MySQL cPanel, SSL aktif, document root diarahkan ke `backend/public`). Runbook lengkap tersedia di [anymhost-setup.md](anymhost-setup.md), [anymhost-deployment.md](anymhost-deployment.md), dan [deployment.md](deployment.md).

```bash
# Pembaruan kode aman di server SSH:
cd ~/wasana && git pull origin main
cd backend
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan optimize
```

---

## 17. Backup dan Restore

- **Server AnymHost:** Tersedia **JetBackup** harian di cPanel dan ekspor `mysqldump --single-transaction` via SSH sebelum perubahan skema atau data.
- **Lokal & Uji Restore:** Backup `.sql` / `.sql.gz` disimpan **di luar repository** dan diblokir oleh `.gitignore` (`*.sql`, `*.sql.gz`). Prosedur lengkap backup dan verifikasi restore tersedia di Bagian 5–6 [deployment.md](deployment.md).

---

## 18. Troubleshooting Ringkas

| Gejala | Penyebab Umum | Penanganan |
|---|---|---|
| Flutter command macet di sandbox / path panjang | Pembatasan sandbox Windows atau `dart format .` memindai `build/` | Gunakan `dart format lib test integration_test` |
| `INSTALL_FAILED_USER_RESTRICTED` / `UPDATE_INCOMPATIBLE` di HP | Layar HP terkunci/MIUI prompt belum diizinkan, atau beda tanda tangan debug vs release | Buka layar HP & aktifkan *Install via USB*, atau `adb uninstall com.wasana.wasana_mobile` sebelum memasang release APK |
| `HTTP 409 BOOKING_DATE_CONFLICT` saat Admin konfirmasi | Sudah ada booking lain berstatus `confirmed` di tanggal acara yang sama | Aturan MVP: maksimal 1 event `confirmed` per tanggal; koordinasikan dengan customer |
| Gambar upload paket ditolak (`422`) | Format bukan JPEG/PNG/WebP atau ukuran > `5 MB` | Kompres/konversi gambar maksimal `5 MB` (`PackageImageValidator`) |
| `GradleException: Android release signing belum dikonfigurasi` | File `mobile/android/key.properties` belum disiapkan | Salin template `key.properties` mengarah ke lokasi keystore privat eksternal |

---

## 19. Batasan Build iOS

- **Status PHASE 14:** `Partially Completed` (**Build & Signing iOS `Blocked`**).
- **Penyebab:** Pengembangan berjalan di **Windows 11**, sedangkan syarat resmi Apple App Store Connect mulai **28 April 2026** mewajibkan **Xcode 26+** (`iOS 26 SDK+`), yang hanya berjalan di **macOS Sequoia 15.6+** (atau Tahoe `26.2+`). Perangkat **MacBook Pro 2015 (16 GB RAM, 128 GB SSD)** maksimal resmi hanya mendukung **macOS Monterey (12)** dan tidak memiliki kapasitas disk cukup untuk Xcode modern. Selain itu, **Apple Developer Account** dan iPhone uji belum tersedia.
- Konfigurasi source iOS (`Info.plist`, `ITSAppUsesNonExemptEncryption=false`, `AppIcon`, `LaunchScreen`, SPM `FlutterGeneratedPluginSwiftPackage`) telah disiapkan di `mobile/ios/` dan siap dibuild begitu host macOS kompatibel tersedia — lihat [build-ios.md](build-ios.md).

---

## 20. Cara Melanjutkan Pengembangan

1. Mulai selalu dari `AGENTS.md` dan [progress.md](progress.md) sebelum mengubah kode.
2. Tambah fitur secara terpisah di branch kerja, buat test PHPUnit & Flutter terlebih dahulu, jaga aturan non-destruktif database (`migrate --force`, tanpa reset data live), dan verifikasi `pint --test`, `php artisan test`, `flutter analyze`, serta `flutter test`.
3. Untuk publikasi Direct APK dan pembaruan versi berkala (**PHASE 16**), ikuti runbook [direct-apk-distribution.md](direct-apk-distribution.md) serta [distribution-roadmap.md](distribution-roadmap.md).
