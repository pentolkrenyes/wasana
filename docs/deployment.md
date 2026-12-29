# Panduan Persiapan Deployment & Operasional Production — WASANA Mobile

> **Ruang lingkup dokumen:** Dokumen ini berisi checklist teknis umum kesiapan server & database **PHASE 11**. Target hosting produksi yang ditetapkan pada **PHASE 12** adalah **AnymHost Laravel Hosting (Paket Competent, cPanel, MySQL, LiteSpeed Enterprise)** dengan endpoint target `https://api.wasana.web.id` — lihat panduan khusus di [anymhost-setup.md](anymhost-setup.md) dan runbook operasional di [anymhost-deployment.md](anymhost-deployment.md). (Rencana lama Supabase/Render dibatalkan sepenuhnya.)

---

## 1. Spesifikasi Kebutuhan Server Production

| Komponen | Requirement Minimum Terverifikasi | Catatan |
|---|---|---|
| PHP | `^8.3` (`8.3.30` teruji) | Ekstensi wajib: `pdo_mysql`, `mbstring`, `openssl`, `fileinfo`, `json`, `ctype`, `tokenizer`, `xml` |
| Framework Backend | Laravel `^13.17` (`v13.49.0`), Sanctum `v4.5.0` | Prefix API: `/api/v1` |
| Database | MySQL `8.0+` (`8.0.30` teruji) | Charset `utf8mb4`, collation `utf8mb4_unicode_ci`, zona waktu operasional `Asia/Jakarta` |
| Web Server & TLS | Nginx / Apache + Reverse Proxy HTTPS | Wajib sertifikat TLS valid (HTTPS only) untuk endpoint produksi & media `/storage` |
| Composer | `2.x` | Jalankan `composer install --no-dev --optimize-autoloader` |
| Storage | `backend/storage/` & `backend/bootstrap/cache/` writable | Symlink `public/storage -> storage/app/public` wajib aktif |

---

## 2. Konfigurasi Environment Production

Gunakan [backend/.env.production.example](../backend/.env.production.example) sebagai template (tanpa credential bawaan) dan salin menjadi `.env` hanya pada server production dengan izin file ketat (`chmod 600 .env`).

Variabel kunci yang **wajib** diverifikasi sebelum live:

| Variabel | Nilai Production | Alasan |
|---|---|---|
| `APP_ENV` | `production` | Mengaktifkan kebijakan production (termasuk CORS ketat & cache) |
| `APP_DEBUG` | `false` | Memastikan `bootstrap/app.php` tidak pernah membocorkan stack trace, path filesystem, atau detail SQL |
| `APP_KEY` | Hasil `php artisan key:generate --force` | Enkripsi & integritas aplikasi Laravel |
| `APP_URL` | `https://<domain-api>` | Dipakai [PublicMediaUrl.php](../backend/app/Support/PublicMediaUrl.php) & disk `public` membentuk URL media absolut HTTPS |
| `APP_TIMEZONE` | `Asia/Jakarta` | Selaras validasi tanggal acara & dashboard `Asia/Jakarta` |
| `DB_CONNECTION` | `mysql` | Gunakan user MySQL khusus berhak akses minimal ke database WASANA (bukan `root` tanpa password) |
| `SANCTUM_TOKEN_EXPIRATION` | `43200` (**menit** = 30 hari) atau misal `720` (**menit** = 12 jam) | Satuan **menit** di [sanctum.php](../backend/config/sanctum.php). `43200` = `60 × 24 × 30` (30 hari); `720` = 12 jam bila butuh sesi lebih singkat. Nilai kosong fallback ke `43200` |
| `CORS_ALLOWED_ORIGINS` | Daftar HTTPS dipisahkan koma (misal `https://app.example.com`) atau kosong bila hanya mobile native | Diatur eksplisit pada [cors.php](../backend/config/cors.php); pada `APP_ENV=production`, nilai kosong menonaktifkan wildcard `*` |
| `LOG_CHANNEL` / `LOG_STACK` | `daily` dengan `LOG_DAILY_DAYS=30` | [logging.php](../backend/config/logging.php) membaca `LOG_DAILY_DAYS` (default Laravel `14` hari jika tidak diisi; `.env.production.example` menyetel `LOG_DAILY_DAYS=30` untuk retensi aktif 30 hari) |
| `LOG_LEVEL` | `warning` (atau `error`) | Menghindari logging `debug`/`info` berlebihan pada traffic normal |

> [!CAUTION]
> Jangan pernah menyimpan file `.env`, backup `.sql`, signing keystore Android (`.jks`), atau credential `ADMIN_SEED_PASSWORD` ke Git maupun direktori web publik (`public/`).

---

## 3. Langkah Setup Backend di Server Production (Ruang Lingkup PHASE 12)

Urutan perintah standar pada server saat rilis backend (setelah source code ditarik & `.env` dikonfigurasi):

```bash
cd backend

# 1. Pasang dependency runtime tanpa package dev
composer install --no-dev --optimize-autoloader

# 2. Generate APP_KEY (hanya saat inisialisasi awal server)
php artisan key:generate --force

# 3. Verifikasi & aktifkan symlink media paket/galeri
php artisan storage:link

# 4. Jalankan migration secara aman (DILARANG menjalankan migrate:fresh pada DB live)
php artisan migrate --force

# 5. Seed data master awal (paket Aruna/Maheswara/Paramita, galeri placeholder, app_settings)
#    Catatan: jalankan hanya pada database kosong awal; jangan meng-seed data dummy ke production
php artisan db:seed --class=PackageSeeder --force
php artisan db:seed --class=AppSettingSeeder --force

# 6. Cache konfigurasi, route, & event Laravel
php artisan optimize
```

### 3.1 Provisioning Akun Admin Secara Aman

Jangan pernah menggunakan password default atau menyimpan password admin di `.env` permanen. Buat akun admin melalui CLI interaktif server:

```bash
cd backend
php artisan wasana:create-admin
```

Command [CreateAdminCommand.php](../backend/app/Console/Commands/CreateAdminCommand.php) menormalkan nomor WhatsApp (`628...`), memeriksa keunikan WhatsApp & email, menolak password di bawah 8 karakter, dan meminta input password tersembunyi secara interaktif.

---

## 4. Konfigurasi Build Mobile Production (`mobile/`)

Pada saat build release Android (`PHASE 13`) atau iOS (`PHASE 14`):

1. `APP_ENV=production` **wajib** disertai `API_BASE_URL` berprotokol **`https://`**, karena [AppConfig.resolveBaseUrl](../mobile/lib/core/config/app_config.dart) menolak URL kosong maupun URL `http://` tidak terenkripsi saat `APP_ENV=production`.
2. Manifest rilis utama [AndroidManifest.xml](../mobile/android/app/src/main/AndroidManifest.xml) tidak mengaktifkan `android:usesCleartextTraffic="true"` (cleartext hanya ada di `src/debug/` dan `src/profile/`).
3. [Info.plist](../mobile/ios/Runner/Info.plist) tidak mengaktifkan `NSAllowsArbitraryLoads`, menjaga App Transport Security (ATS) HTTPS default iOS tetap aktif.
4. `SafeLoggingInterceptor` di [api_interceptors.dart](../mobile/lib/core/network/api_interceptors.dart) nonaktif secara otomatis saat `kReleaseMode` maupun `AppConfig.isProduction`.

Contoh perintah build release (dijalankan pada PHASE 13):

```bash
cd mobile
flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://<domain-api>/api/v1
```

---

## 5. Strategi Backup, Retensi, & Restore Database MySQL

### 5.1 Kebijakan Backup
- **Frekuensi:** Backup harian otomatis minimal 1x/hari (luar jam puncak operasional `Asia/Jakarta`), ditambah backup manual wajib **sebelum** menjalankan `php artisan migrate --force` pada rilis baru.
- **Lokasi Penyimpanan:** Direktori privat di luar `backend/public/` (misalnya `/var/backups/wasana-mysql/`) dengan hak akses `700` milik user sistem/service backup dan salinan terenkripsi off-site.
- **Yang Harus Dicadangkan:** Database MySQL (`users`, `packages`, `package_features`, `bookings`, `booking_status_logs`, `galleries`, `app_settings`, `migrations`, `personal_access_tokens`) **dan** folder media upload `backend/storage/app/public/packages/`.

### 5.2 Perintah Backup & Restore Konsisten (InnoDB)

**Backup konsisten tanpa mengunci tabel baca (`--single-transaction`):**

```bash
mysqldump -h 127.0.0.1 -P 3306 -u <db_user> -p \
  --single-transaction --routines --triggers \
  wasana > /var/backups/wasana-mysql/wasana_$(date +%Y%m%d_%H%M%S).sql
```

**Restore ke database uji terisolasi untuk verifikasi rutin (jangan menimpa DB live secara langsung sebelum verifikasi):**

```bash
mysql -h 127.0.0.1 -P 3306 -u <db_user> -p \
  -e "CREATE DATABASE IF NOT EXISTS wasana_restore_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

mysql -h 127.0.0.1 -P 3306 -u <db_user> -p wasana_restore_test < /var/backups/wasana-mysql/wasana_backup.sql
```

> [!IMPORTANT]
> Simulasi dump + restore end-to-end ini telah diuji langsung pada PHASE 11 menggunakan `mysqldump.exe` & `mysql.exe` (MySQL `8.0.30`) terhadap database `wasana` (`24.948` bytes dump -> restore ke database terisolasi `wasana_restore_test` -> verifikasi seluruh baris tabel identik -> penghapusan DB & file sementara).

---

## 6. Monitoring, Logging, & Pemeliharaan

- **Health Check Endpoint:** `GET https://<domain-api>/api/v1/health` mengembalikan status service (`ok`), `timezone` (`Asia/Jakarta`), dan `timestamp` ISO-8601. Gunakan untuk uptime monitor eksternal maupun probe reverse proxy setiap 1–5 menit.
- **Log Aplikasi:** Pantau `backend/storage/logs/laravel-*.log` (menggunakan driver `daily` dengan retensi `LOG_DAILY_DAYS=30` hari sesuai [backend/.env.production.example](../backend/.env.production.example); default [logging.php](../backend/config/logging.php) `14` hari bila `LOG_DAILY_DAYS` tidak disetel). Pastikan tidak ada token Bearer atau password tercatat di log.
- **Pembersihan & Pruning Token Kedaluwarsa:** Jadwalkan cron server harian (misal pukul `02:00 Asia/Jakarta`):
  ```bash
  php artisan sanctum:prune-expired --hours=24
  ```
  Perintah ini menghapus token Sanctum pada tabel `personal_access_tokens` yang masa berlakunya (`expires_at`, dihitung dari `SANCTUM_TOKEN_EXPIRATION` dalam satuan menit) sudah terlewati lebih dari 24 jam, sehingga ukuran tabel tetap terjaga.
- **Larangan Operasi Destruktif:** Jangan pernah menjalankan `php artisan migrate:fresh`, `migrate:reset`, `db:wipe`, atau menghapus direktori `backend/storage/app/public/packages/` pada server production.
