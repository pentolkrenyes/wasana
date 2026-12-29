# Runbook Deployment & Operasional AnymHost — WASANA Backend

> **Status dokumen:** Disiapkan pada **PHASE 12 — Stage A (Preflight Audit)**. Dokumen ini menjadi panduan eksekusi resmi deployment Laravel REST API ke **AnymHost Competent Hosting (`https://api.wasana.web.id`)** sekaligus menggantikan seluruh rencana lama Supabase/Render (dibatalkan; stack tetap 100% Laravel + MySQL + AnymHost).

---

## 1. Fase Eksekusi Bertahap PHASE 12

1. **Stage A — Preflight Compatibility & Domain Audit (`DONE`):** Audit lokal `composer.json`/`composer.lock`, `.htaccess`, `BookingService` MySQL `GET_LOCK`, seeders, storage, cron, DNS (`163.223.227.5`), serta probe HTTPS pasif `api.wasana.web.id`.
2. **Stage B — Verifikasi Server & Setup cPanel (`BLOCKED — menunggu akses SSH/cPanel`):** Verifikasi PHP `8.3` CLI & ekstensi (`php -m`), naikkan batas upload PHP Selector, buat DB & user MySQL production, dan arahkan Document Root `api.wasana.web.id` ke `backend/public` di luar `public_html`.
3. **Stage C — Deploy Laravel & Inisialisasi Data (`BLOCKED — menunggu Stage B`):** Clone repo, `composer install --no-dev --optimize-autoloader`, konfigurasi `.env` server, `key:generate`, `storage:link`, `migrate --force`, seeder aman (`PackageSeeder`, `AppSettingSeeder`, `GallerySeeder`), `php artisan wasana:create-admin`, aktifkan Force HTTPS Redirect, dan `php artisan optimize`.
4. **Stage D — Uji Produksi End-to-End & Verifikasi Flutter (`BLOCKED — menunggu Stage C`):** Jalankan skenario pengujian Health, Customer, Admin, Booking Conflict `409`, Storage upload/access, & Role Authorization menggunakan akun uji non-produksi, lalu bersihkan data uji.

---

## 2. Langkah Deploy Laravel di Server AnymHost (Stage C)

Jalankan perintah berikut melalui SSH setelah seluruh prasyarat **Stage B** terverifikasi:

```bash
# 1. Tarik source code pada folder aplikasi di luar public_html
cd ~
git clone <URL_REPO_GIT> wasana
cd ~/wasana
git checkout main
cd ~/wasana/backend

# 2. Pasang dependency produksi (gunakan path PHP 8.3 hasil verifikasi Stage B)
composer install --no-dev --optimize-autoloader

# 3. Buat .env produksi dari template (isi DB_*, APP_URL=https://api.wasana.web.id, dll.)
cp .env.production.example .env
chmod 600 .env
# Edit .env memakai editor terminal (nano / vi) untuk mengisi DB_DATABASE, DB_USERNAME, DB_PASSWORD

# 4. Generate APP_KEY unik server (simpan backup key ini secara terpisah & aman!)
php artisan key:generate --force

# 5. Aktifkan public storage symlink & pastikan izin direktori runtime
php artisan storage:link
chmod -R 755 storage bootstrap/cache

# 6. Jalankan migration secara aman (DILARANG migrate:fresh / migrate:refresh)
php artisan migrate --force

# 7. Jalankan seeder data master resmi (paket, app_settings, galeri placeholder)
#    AdminSeeder dilewati otomatis karena ADMIN_SEED_* kosong
php artisan db:seed --class=PackageSeeder --force
php artisan db:seed --class=AppSettingSeeder --force
php artisan db:seed --class=GallerySeeder --force

# 8. Buat akun Admin awal secara interaktif dan aman
php artisan wasana:create-admin

# 9. Optimasi cache konfigurasi, route, dan view production
php artisan optimize
```

> [!WARNING]
> **DILARANG** menjalankan `php artisan migrate:fresh`, `php artisan migrate:refresh`, atau `db:wipe` pada database production. Selalu buat backup manual sebelum menjalankan `php artisan migrate --force` pada pembaruan berikutnya.

---

## 3. Matriks Environment Production Target (`backend/.env` Server)

Sesuaikan variabel berikut pada `.env` server AnymHost (jangan pernah simpan nilai rahasia di Git):

| Variabel | Nilai Target Server | Keterangan |
|---|---|---|
| `APP_NAME` | `WASANA` (atau `"WASANA API"`) | Ditampilkan pada endpoint `/api/v1/health` |
| `APP_ENV` | `production` | Mengaktifkan kebijakan produksi & CORS ketat |
| `APP_DEBUG` | `false` | Wajib `false` agar exception tidak membocorkan detail server |
| `APP_KEY` | Hasil `php artisan key:generate --force` | Rahasia enkripsi server; backup aman di password manager |
| `APP_URL` | `https://api.wasana.web.id` | Basis URL absolut HTTPS & disk `public` |
| `APP_TIMEZONE` | `Asia/Jakarta` | Selaras validasi tanggal acara & dashboard |
| `LOG_CHANNEL` / `LOG_STACK` | `daily` | Rotasi harian ke `storage/logs/laravel-*.log` |
| `LOG_LEVEL` | `warning` | Mencatat warning/error tanpa spam log debug |
| `LOG_DAILY_DAYS` | `30` | Dibaca oleh `config/logging.php` (`LOG_DAILY_DAYS`) |
| `DB_CONNECTION` | `mysql` | Gunakan koneksi MySQL cPanel |
| `DB_HOST` | `127.0.0.1` (atau `localhost` sesuai cPanel) | Port `3306` |
| `DB_DATABASE` | `<cpanel_db_name>` | Database production khusus WASANA |
| `DB_USERNAME` | `<cpanel_db_user>` | User MySQL berhak akses minimal |
| `DB_PASSWORD` | `<cpanel_db_password>` | Password kuat acak (hanya di server) |
| `CORS_ALLOWED_ORIGINS` | Kosong (atau domain HTTPS bila ada web client) | Nilai kosong menonaktifkan wildcard `*` di `config/cors.php` |
| `SANCTUM_TOKEN_EXPIRATION` | `43200` | Satuan **menit** (`43200` = `30 hari`) |
| `FILESYSTEM_DISK` | `public` (atau `local`) | Catatan: `AdminPackageService` & `PublicMediaUrl` selalu memanggil `Storage::disk('public')` secara eksplisit |

---

## 4. Pengujian Production Pasca-Deploy (Stage D Checklist)

Setelah Laravel terpasang di `https://api.wasana.web.id`, uji secara berurutan memakai data uji terkendali (bukan data pelanggan nyata) lalu bersihkan record uji bila diperlukan:

| Grup | Skenario Verifikasi | Ekspektasi |
|---|---|---|
| **A. Health & TLS** | `GET http://api.wasana.web.id/api/v1/health`, `GET https://api.wasana.web.id/api/v1/health`, route non-existent | HTTP redirect ke HTTPS (`301`/`308`), HTTPS membalas `200` `timezone: Asia/Jakarta`, koneksi DB sukses, 404 mengembalikan JSON standar tanpa trace |
| **B. Customer Flow** | Register akun uji -> Login -> `GET /packages` -> `GET /packages/{id}` -> `POST /bookings` -> `GET /my-bookings` | Paket Aruna/Maheswara/Paramita tampil dari MySQL, booking tersimpan dengan kode `WSN-...` & snapshot |
| **C. Admin Flow** | Login via akun `wasana:create-admin` -> `GET /admin/dashboard` -> `GET /admin/bookings` -> detail -> `PATCH /admin/bookings/{id}/status` + `internal_note` | Statistik DB akurat, transisi status tercatat di `booking_status_logs`, `internal_note` tersimpan hanya untuk admin |
| **D. Booking Conflict** | Dua booking di tanggal sama -> konfirmasi #1 (`confirmed`) -> konfirmasi #2 | Konfirmasi #2 ditolak **HTTP `409`** (`BOOKING_DATE_CONFLICT`), tidak terjadi double booking |
| **E. Storage & Media** | Admin upload foto paket JPEG/PNG/WebP `<= 5 MB` -> akses URL `https://api.wasana.web.id/storage/packages/...` -> ganti foto -> tolak file non-gambar / >5 MB | URL media HTTPS bisa dibuka (`200 OK`), file lama terhapus setelah commit, file invalid ditolak `422` |
| **F. Authorization** | Customer memanggil `/admin/*` -> Customer A akses booking Customer B | Admin API membalas `403`, booking milik pengguna lain membalas `404`, `internal_note` tidak pernah muncul di `/my-bookings*` |
| **G. Integrasi Flutter** | Jalankan build Flutter dengan `--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id/api/v1` | Login customer/admin, fetch paket/galeri, booking, update status, WhatsApp deep link, & tampil foto HTTPS berjalan normal |

---

## 5. Prosedur Backup, Rollback, & Pemulihan Insiden

### 5.1 Verifikasi JetBackup & Backup Manual Wajib
- **JetBackup cPanel:** Verifikasi jadwal backup harian, masa retensi, serta uji apakah backup mencakup **Home Directory (`storage/app/public/`)** dan **Database MySQL**. Backup otomatis provider tidak menggantikan backup manual sebelum rilis/migrasi.
- **Backup Manual Pra-Rilis (SSH):**
  ```bash
  mkdir -p ~/backups
  chmod 700 ~/backups
  mysqldump -h 127.0.0.1 -u <DB_USER> -p --single-transaction --routines --triggers <DB_NAME> > ~/backups/wasana_$(date +%Y%m%d_%H%M%S).sql
  tar -czf ~/backups/wasana_storage_$(date +%Y%m%d_%H%M%S).tar.gz -C ~/wasana/backend/storage/app/public .
  ```

### 5.2 Rollback Release & Gagal Migration
1. Aktifkan mode maintenance sebelum rollback: `php artisan down --retry=60`.
2. Jika migration baru gagal dan merusak skema, **jangan** jalankan `migrate:fresh`; restore database dari dump backup pra-rilis (`mysql <DB_NAME> < ~/backups/wasana_....sql`) atau jalankan `php artisan migrate:rollback --step=1` hanya jika migration bersifat aditif dan teruji aman.
3. Kembalikan kode ke tag Git checkpoint sebelumnya:
   ```bash
   cd ~/wasana
   git checkout <TAG_STABIL_SEBELUMNYA>
   cd backend
   composer install --no-dev --optimize-autoloader
   php artisan optimize:clear
   php artisan optimize
   php artisan up
   ```

### 5.3 Recovery `APP_KEY` & Credential Database
- **`APP_KEY` hilang/tertimpa:** Generate ulang dengan `php artisan key:generate --force` hanya sebagai opsi terakhir (catatan: token Sanctum tetap valid karena memakai SHA-256 hash di DB, namun session cookie/data terenkripsi lama menjadi tidak valid; selalu simpan salinan `APP_KEY` server di password manager offline tim).
- **Credential DB bocor/berubah:** Buat password baru di cPanel **Manage MySQL Databases**, perbarui `DB_PASSWORD` di `/home/<CPANEL_USER>/wasana/backend/.env`, lalu jalankan `php artisan config:clear && php artisan config:cache`.
