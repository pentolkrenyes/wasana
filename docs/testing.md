# Panduan & Hasil Testing — WASANA Mobile & Backend

Dokumen ini merangkum cara menjalankan seluruh suite pengujian backend Laravel dan mobile Flutter **WASANA Mobile**, hasil verifikasi **PHASE 10 (Integrasi End-to-End & Quality Assurance)**, daftar bug beserta perbaikannya, serta batasan pengujian yang tersisa.

---

## 1. Environment Pengujian Terverifikasi

| Komponen | Versi / Detail Terverifikasi | Catatan |
|---|---|---|
| OS Host | Windows 11 | Target Android & preparation source iOS |
| PHP / Composer | PHP `8.3.30` / Composer `2.9.7` | Laragon |
| Laravel Backend | `laravel/framework v13.49.0`, Pint `v1.33.0`, PHPUnit `12.5.51` | Zona waktu operasional `Asia/Jakarta` |
| Database Testing | MySQL `8.0.30` (`wasana_test` pada `127.0.0.1:3306`) & SQLite `:memory:` | Database development `wasana` dijaga tetap terpisah & utuh |
| Flutter / Dart | Flutter `3.50.4` / Dart `3.14.4` | `flutter_lints ^6.0.0`, `integration_test` SDK |
| Perangkat Android Fisik | `2312FPCA6G` (`qsvobutg4xwomjrk`), Android `16`, `1080x2400` | Terhubung via USB (`adb reverse tcp:8010 tcp:8010`) |
| Emulator Android | `Medium_Phone_API_37.0` (Android 37 preview) | Tersedia pada AVD, namun macet di `adb offline` saat boot (digantikan perangkat fisik nyata untuk E2E) |

---

## 2. Pengujian Backend (`backend/`)

- **Code Formatting (Laravel Pint):**
  ```bash
  cd backend
  php vendor/bin/pint --test
  ```
- **Feature & Unit Tests (SQLite in-memory):**
  ```bash
  cd backend
  php artisan test
  ```
- **Feature & Unit Tests (MySQL `wasana_test` — jangan jalankan terhadap `wasana`):**
  ```powershell
  cd backend
  $env:DB_CONNECTION="mysql"
  $env:DB_HOST="127.0.0.1"
  $env:DB_PORT="3306"
  $env:DB_DATABASE="wasana_test"
  $env:DB_USERNAME="root"
  $env:DB_PASSWORD=""
  php artisan test
  ```

---

## 3. Pengujian Aplikasi Mobile Flutter (`mobile/`)

- **Format, Static Analysis, Unit/Widget Tests, & Debug APK:**
  ```bash
  cd mobile
  dart format lib test integration_test
  flutter analyze
  flutter test
  flutter build apk --debug
  ```
- **Cakupan Automated Unit, Repository, Provider, & Widget Tests (`58 tests`):**
  - `test/core/utils/formatters_test.dart` — Rupiah formatter, tanggal Indonesia `Asia/Jakarta`, normalisasi WA, UUID v4, dan URI WhatsApp.
  - `test/core/config/app_config_and_network_test.dart` — Resolver `API_BASE_URL`, `SecureStorageService`, interceptor token/401, `ApiErrorMapper`, DTO parsing.
  - `test/core/routing/app_routes_guard_test.dart` — Role-based redirect guard untuk tamu, customer, dan admin.
  - `test/core/widgets/design_system_widgets_test.dart` — Theme dual-role, komponen reusable, responsivitas `320px`.
  - `test/features/auth/auth_repository_and_screens_test.dart` — Login, register, verifikasi sesi `/profile`, edit profil, logout, dan redirect role.
  - `test/features/customer/home_packages_gallery_test.dart` — Integrasi API publik Beranda, Paket, Detail Paket (`404`/nonaktif), Galeri (filter kategori, pagination, placeholder).
  - `test/features/customer/booking_flow_and_history_test.dart` — Form booking, idempotency retry & UUID baru, anti-double-submit, penanganan `409`/`422`, layar sukses, filter status `Booking Saya`, detail timeline, privasi `internal_note`, serta regression test invalidasi cache provider saat pergantian sesi akun (`userA -> logout -> userB`).
  - `test/features/admin/admin_dashboard_and_auth_test.dart` — Guard rute sub-admin, `401` cleanup + redirect ke login, parsing & tampilan 11 KPI dashboard, error `500`/retry, `403` access denied, tanpa angka pendapatan fiktif, responsivitas `320px`.
  - `test/features/admin/admin_bookings_test.dart` — Aturan transisi status backend, daftar booking + debounce search + filter status + pagination, detail booking (snapshot harga/crew/fasilitas + `internal_note`), tombol WhatsApp manual, konfirmasi status + penolakan `409 Conflict` & alasan pembatalan wajib dari `confirmed`.
  - `test/features/admin/admin_packages_test.dart` — Validator foto `JPEG`/`PNG`/`WebP` `<= 5 MB`, daftar & filter aktif paket, arsip aman via dialog konfirmasi, form tambah/edit paket dengan integer Rupiah, dynamic reorderable features, upload `multipart/form-data` (`POST` + `_method=PATCH` pada edit), penanganan error `422` tanpa kehilangan gambar.
  - `test/features/admin/admin_clients_and_profile_test.dart` — Daftar & detail klien read-only (pencarian, pagination, status summary, riwayat booking klik -> detail booking, WhatsApp launcher), `AdminProfileScreen`, edit profil, ubah password, & konfirmasi logout + pembersihan secure storage.
  - `test/widget_test.dart` — Splash screen, Welcome, `CustomerShell` 4 menu, real `AdminShell` 5 menu & responsivitas tablet.

---

## 4. Menjalankan Live E2E Integration Test pada Perangkat Android (`integration_test/app_e2e_test.dart`)

1. Siapkan server Laravel terisolasi terhadap database MySQL **`wasana_test`** (pastikan akun admin uji dibuat hanya via variabel environment sementara):
   ```powershell
   cd backend
   $env:DB_CONNECTION="mysql"
   $env:DB_HOST="127.0.0.1"
   $env:DB_PORT="3306"
   $env:DB_DATABASE="wasana_test"
   $env:DB_USERNAME="root"
   $env:DB_PASSWORD=""
   php artisan migrate --force
   $env:ADMIN_SEED_NAME="Admin E2E WASANA"
   $env:ADMIN_SEED_PHONE="<NOMOR_ADMIN_TEST>"
   $env:ADMIN_SEED_EMAIL="admin-e2e@wasana.test"
   $env:ADMIN_SEED_PASSWORD="<PASSWORD_ADMIN_TEST>"
   php artisan db:seed --force
   php artisan serve --host=0.0.0.0 --port=8010
   ```
2. Hubungkan perangkat Android fisik (atau emulator) dengan USB debugging aktif:
   - **Perangkat fisik via USB `adb reverse`:**
     ```powershell
     adb -s <DEVICE_ID> reverse tcp:8010 tcp:8010
     cd mobile
     flutter test integration_test/app_e2e_test.dart -d <DEVICE_ID> --dart-define=API_BASE_URL=http://127.0.0.1:8010/api/v1 --dart-define=E2E_ADMIN_PHONE=<NOMOR_ADMIN_TEST> --dart-define=E2E_ADMIN_PASSWORD=<PASSWORD_ADMIN_TEST>
     ```
   - **Perangkat fisik via LAN Wi-Fi tanpa kabel:** ganti `API_BASE_URL=http://<IP_LAN_PC>:8010/api/v1`.
   - **Android Emulator:** gunakan `--dart-define=API_BASE_URL=http://10.0.2.2:8010/api/v1`.

---

## 5. Hasil Automated & Live E2E Testing (PHASE 10)

| Pemeriksaan | Lingkungan / Target | Hasil | Detail |
|---|---|---|---|
| Laravel Pint (`php vendor/bin/pint --test`) | `backend/` | **PASS** | Exit code `0` (`result: passed`) |
| Backend Feature & Unit Tests | SQLite `:memory:` | **PASS** | `44` tests, `459` assertions, `38576ms`, exit code `0` |
| Backend Feature & Unit Tests | MySQL `wasana_test` | **PASS** | `44` tests, `459` assertions, `13109ms`, exit code `0` |
| `dart format lib test integration_test` | `mobile/` | **PASS** | `119` files checked, exit code `0` |
| `flutter analyze` | `mobile/` | **PASS** | `No issues found! (ran in 19.5s)`, exit code `0` |
| `flutter test` | `mobile/test/` | **PASS** | `58/58` tests passed (`1m27s`, exit code `0`) |
| `flutter build apk --debug` | `mobile/` | **PASS** | `187.5s` -> `app-debug.apk` (`208.337.828` bytes), exit code `0` |
| Live E2E (`integration_test/app_e2e_test.dart`) | Android `2312FPCA6G` <-> Laravel `:8010` <-> MySQL `wasana_test` | **PASS** | `02:02 +1: All tests passed!` (`4m30s` total inc. Gradle build, exit code `0`) |

### Matriks Skenario End-to-End (Skenario A–E)

| Skenario | Status | Ringkasan Langkah & Hasil Aktual Terverifikasi (Live Android + Laravel + MySQL) |
|---|---|---|
| **A — Customer Baru** | **PASS** | Customer A mendaftar via UI (`POST /register` -> `201`), melihat Beranda & `Paket Aruna` (`4 Crew`, `Rp1.500.000`), mengajukan booking dengan `Idempotency-Key` (`POST /bookings` -> `201`, kode `WSN-20261229-WA38VA`, status `pending`, `package_price_snapshot = 1500000`), dan memverifikasi di **Booking Saya**. |
| **B — Admin Memproses Booking** | **PASS** | Admin login (`POST /login` -> `200`), membuka Dashboard (`GET /admin/dashboard`), membuka booking Customer A, mengisi `internal_note` (`RAHASIA_INTERNAL_E2E_682614`) dan mengubah status `pending -> contacted -> confirmed` (`PATCH /admin/bookings/3/status` -> `200`), tercatat di `booking_status_logs` (3 entri log). Customer A login kembali dan melihat status terkini **`Dikonfirmasi`** tanpa kebocoran `internal_note`. |
| **C — Konfirmasi & Konflik Tanggal** | **PASS** | Customer B mendaftarkan booking kedua (`WSN-20261229-552A8N`) pada tanggal acara yang sama (`2027-01-05`). Setelah booking Customer A dikonfirmasi (`confirmed_event_date = 2027-01-05`), upaya Admin mengonfirmasi booking Customer B ditolak backend dengan HTTP **`409 Conflict`**. Flutter menampilkan pesan `"Tanggal acara sudah digunakan oleh booking lain. Silakan periksa kalender pemesanan."` dan booking Customer B tetap `pending` tanpa log palsu. |
| **D — Update Paket & Snapshot** | **PASS** | Admin mengubah harga `Paket Aruna` dari `Rp1.500.000` menjadi `Rp1.750.000` sekaligus mengunggah foto PNG (`POST /admin/packages/21` `_method=PATCH` -> `200` + fetch gambar `200` `/storage/packages/...` dalam `42.60ms`). Customer melihat katalog terbaru `Rp1.750.000`, sementara detail booking lama Customer A tetap menampilkan snapshot `Rp1.500.000` & daftar fasilitas asli. |
| **E — Pembatasan Akses & Keamanan** | **PASS** | Token live Customer B ditolak **`404`** saat mengakses `/my-bookings/{bookingAId}` dan **`403`** pada `/admin/dashboard`, `POST /admin/packages`, serta `PATCH /admin/bookings/{id}/status`. GoRouter mengalihkan `/admin/dashboard` kembali ke `/home`. Token korup/tidak valid memicu **`401`** di `/profile`, menghapus token lokal, dan mengembalikan pengguna ke layar login. |

---

## 6. Bug & Perbaikan Selama PHASE 10

| # | Bug / Temuan & Severity | Penyebab | File Diubah & Solusi | Hasil Regression Test |
|---|---|---|---|---|
| 1 | **Android Debug Cleartext HTTP Diblokir** (*Blocker*) | Android 9+ memblokir trafik HTTP non-HTTPS secara default, sedangkan manifest `debug` & `profile` belum mengizinkan HTTP untuk `10.0.2.2` / IP LAN dev. | Menambahkan `android:usesCleartextTraffic="true"` hanya pada [debug/AndroidManifest.xml](../mobile/android/app/src/debug/AndroidManifest.xml) dan [profile/AndroidManifest.xml](../mobile/android/app/src/profile/AndroidManifest.xml) (`main/AndroidManifest.xml` release tetap ketat HTTPS). | APK debug berhasil berkomunikasi HTTP live ke Laravel pada perangkat Android 16 (`2312FPCA6G`). |
| 2 | **URL Media Backend Mengarah ke `localhost` untuk Emulator/LAN** (*Major*) | [PublicMediaUrl.php](../backend/app/Support/PublicMediaUrl.php) memakai `Storage::disk('public')->url()` dari `APP_URL=http://localhost:8000` sehingga `image_url` gagal dimuat emulator (`10.0.2.2`) / perangkat LAN. | Menambahkan resolusi host/scheme dari request aktif ketika URL konfigurasi lokal (`localhost`/`127.0.0.1`) di [PublicMediaUrl.php](../backend/app/Support/PublicMediaUrl.php) serta meneruskan `$request` pada `PackageResource`, `AdminPackageResource`, `GalleryResource`, dan `PublicSettingResource`. | Ditambahkan test di [PublicApiTest.php](../backend/tests/Feature/PublicApiTest.php) (`http://10.0.2.2:8010/...` lulus) + gambar paket termuat HTTP `200` di perangkat fisik (`42.60ms`). |
| 3 | **Stale Riverpod Cache Saat Pergantian Akun di Perangkat Sama** (*Major*) | `MyBookingsNotifier`, `BookingSubmissionNotifier`, `HomeContentNotifier`, `PackagesNotifier`, dan 4 `Admin*Notifier` tidak memantau perubahan `user?.id` pada `authSessionProvider`, berisiko menahan cache sesi sebelumnya saat logout/ganti akun tanpa restart app. | Menambahkan `ref.watch(authSessionProvider.select((s) => s.user?.id))` (dan pengosongan state aman saat `AuthStatus.unauthenticated`) pada 6 file provider Customer & Admin. | Ditambahkan regression test di [booking_flow_and_history_test.dart](../mobile/test/features/customer/booking_flow_and_history_test.dart) (`invalidates myBookingsProvider...` lulus; `58/58` Flutter tests hijau). |

---

## 7. Batasan Pengujian & Ruang Lingkup yang Belum Dapat Dilakukan Penuh

1. **iOS Simulator / Perangkat Fisik iOS:** Belum dapat dijalankan pada host Windows 11 (membutuhkan macOS/Xcode — dijadwalkan di **PHASE 14**).
2. **Android Emulator `Medium_Phone_API_37.0`:** Tersedia di mesin lokal, tetapi berulang kali bertahan pada `adb offline` saat boot sehingga eksekusi live Android dilakukan langsung pada **perangkat Android fisik nyata (`2312FPCA6G`)**.
3. **Pemilih Galeri OS & Aplikasi WhatsApp Pihak Ketiga:** Pada `app_e2e_test.dart`, pengiriman file `multipart/form-data` ke backend & pemuatan gambarnya dari storage terverifikasi nyata ke server, namun input picker memakai `_FakePickedXFile` (bukan klik modal file manager Android manual); pembukaan `wa.me` di aplikasi WhatsApp eksternal dan uji toggle Airplane Mode manual oleh operator tetap dicatat sebagai inspeksi manual terpisah.
