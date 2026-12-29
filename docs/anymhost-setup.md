# Panduan Setup AnymHost Shared Hosting (cPanel) — WASANA Backend

> **Status dokumen:** Disiapkan pada **PHASE 12 — Stage A (Preflight Audit)**. Deployment ke server live AnymHost belum dilakukan; checklist verifikasi SSH & cPanel pada dokumen ini wajib dijalankan sebelum upload aplikasi.

---

## 1. Spesifikasi Target & Lingkungan AnymHost

| Item | Nilai / Target | Catatan Preflight (2026-12-29) |
|---|---|---|
| Provider & Paket | **AnymHost Laravel Hosting — Paket Competent** | 5 GB NVMe Storage, 2 Domain, SSH, Git, Composer, PHP Selector, MySQL, Cron Jobs, SSL Let's Encrypt, JetBackup |
| Server / Control Panel | **Kisaki Client** (cPanel) | Server IP cPanel: `163.223.227.3` |
| Domain Utama Akun | `wasana.my.id` | Saat ini terpetakan ke `/public_html` |
| Domain Pembelian | `wasana.web.id` | Saat ini terpetakan ke `/public_html/wasana.web.id`, DNS A -> `163.223.227.5`, Let's Encrypt aktif |
| Subdomain API Target | **`api.wasana.web.id`** | Saat ini terpetakan ke `/public_html/api.wasana.web.id`, DNS A -> `163.223.227.5`, HTTPS `200 OK` aktif, **Force HTTPS Redirect belum aktif (`http://` masih `200 OK`)** |
| Web Server | LiteSpeed Enterprise | HTTP/3 (`alt-svc: h3`) terdeteksi aktif pada port `443` |
| PHP Selector | CloudLinux PHP `8.3` | Aktif via Account Global Settings; **versi `php` CLI & daftar `php -m` belum diverifikasi via SSH** |

---

## 2. Checklist Verifikasi Prasyarat Provider & cPanel (Wajib Sebelum Deploy)

Jangan berasumsi semua fasilitas aktif hanya dari deskripsi paket. Jalankan pemeriksaan berikut saat sesi SSH / cPanel **Stage B**:

| # | Item Verifikasi | Perintah / Lokasi cPanel | Kriteria Lulus |
|---|---|---|---|
| 1 | PHP CLI versi `>= 8.3` | `which php; php -v` (cek pula `/opt/alt/php83/usr/bin/php -v` atau `/usr/local/bin/ea-php83 -v`) | Output minimal PHP `8.3.x` sesuai constraint `composer.json` (`^8.3`) |
| 2 | PHP Extensions produksi aktif | `php -m` (atau `php83 -m`) | Wajib tersedia: `ctype`, `curl`, `dom`, `fileinfo`, `filter`, `hash`, `iconv`, `json`, `libxml`, `mbstring`, `openssl`, `pcre`, `pdo`, `pdo_mysql`, `session`, `tokenizer`, `xml`, `zip` |
| 3 | Batas upload & memory PHP | cPanel -> **Select PHP Version** -> **Options** | `upload_max_filesize >= 8M` (disarankan `10M`/`16M` agar upload gambar paket `5 MB` tidak terkena `413`), `post_max_size >= 16M`, `memory_limit >= 128M` (`256M` disarankan) |
| 4 | Composer & Artisan CLI | `which composer; composer --version` | Composer 2.x berjalan dengan PHP `8.3` |
| 5 | Document Root di luar `public_html` | cPanel -> **Domains** -> `api.wasana.web.id` -> **Manage** | Dapat diarahkan ke `/home/<CPANEL_USER>/wasana/backend/public` (atau `/home/<CPANEL_USER>/aplikasi/public`), **bukan** `/public_html/api.wasana.web.id` |
| 6 | MySQL Server & Privileges | cPanel -> **Manage MySQL Databases** | User khusus dapat membuat tabel, foreign key, index, serta menjalankan `GET_LOCK`/`RELEASE_LOCK` (`SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX, DROP, REFERENCES`) |
| 7 | Permission & Symlink Storage | SSH: `ln -s` / `php artisan storage:link` | `storage/` & `bootstrap/cache/` writable (`755`/`775`), symlink `public/storage -> ../storage/app/public` terbaca LiteSpeed (`200 OK`, bukan `403`) |
| 8 | Force HTTPS Redirect | cPanel -> **Domains** -> `api.wasana.web.id` | Toggle **Force HTTPS Redirect** aktif agar `http://api.wasana.web.id` mengembalikan `301`/`308` ke `https://` |
| 9 | Batas Resource Hosting | cPanel **Statistics** / info AnymHost | Catat batas CPU, RAM, Entry Processes, dan `nproc` (jangan jalankan daemon `queue:work` di luar batas proses) |
| 10 | Cron Jobs & JetBackup | cPanel -> **Cron Jobs** & **JetBackup** | Cron CLI dapat memanggil binary PHP `8.3`; cek retensi & fitur restore manual DB + files pada JetBackup |

---

## 3. Struktur Direktori Hosting yang Direkomendasikan

Karena repository ini berbentuk monorepo (`backend/` dan `mobile/`), **jangan meletakkan source Laravel di dalam `/public_html`**. Gunakan salah satu layout aman di luar web root:

```text
/home/<CPANEL_USER>/
├── public_html/                        # Tetap bersih untuk wasana.my.id / wasana.web.id; JANGAN taruh source Laravel/vendor/.env di sini
└── wasana/                             # Clone repo Git WASANA (atau folder /aplikasi/ khusus backend)
    └── backend/
        ├── app/
        ├── bootstrap/
        │   └── cache/                  # Writable oleh PHP user
        ├── config/
        ├── database/
        ├── public/                     # <-- TARGET Document Root untuk api.wasana.web.id
        │   ├── .htaccess
        │   ├── index.php
        │   └── storage -> ../storage/app/public
        ├── routes/
        ├── storage/                    # Writable oleh PHP user
        │   ├── app/public/packages/    # Upload foto paket
        │   └── logs/                   # Rotasi daily (LOG_DAILY_DAYS=30)
        ├── vendor/
        ├── artisan
        └── .env                        # chmod 600, berisi credential server (tidak di Git)
```

> [!CAUTION]
> Jika sebelumnya cPanel memetakan `api.wasana.web.id` ke `/public_html/api.wasana.web.id`, pastikan Document Root diubah ke `/home/<CPANEL_USER>/wasana/backend/public` (atau `/home/<CPANEL_USER>/aplikasi/public`), lalu hapus folder `/public_html/api.wasana.web.id` yang kosong/default bila tidak lagi digunakan agar tidak mengekspose isi folder ke publik.

---

## 4. Ringkasan Konfigurasi cPanel per Modul

### 4.1 SSH & Git
1. Aktifkan / akses SSH via cPanel **Terminal** atau klien SSH dengan port & host resmi AnymHost (`Kisaki Client`).
2. Clone repository pada `/home/<CPANEL_USER>/wasana` (atau pull branch `main` pada tag rilis terverifikasi) tanpa meng-commit `.env`.

### 4.2 PHP Selector & Composer
1. Pastikan PHP `8.3` terpilih pada CloudLinux PHP Selector beserta ekstensi wajib di Bagian 2.
2. Bila `php -v` di SSH belum `8.3`, cari binary alt-PHP (`ls -l /opt/alt/php83/usr/bin/php /usr/local/bin/ea-php83`) dan jalankan Composer serta Artisan memakai binary PHP `8.3` tersebut:
   ```bash
   /opt/alt/php83/usr/bin/php /usr/local/bin/composer install --no-dev --optimize-autoloader
   ```
   *(Sesuaikan path aktual binary PHP 8.3 dan Composer pada hasil pemeriksaan SSH Stage B.)*

### 4.3 MySQL Production Database
1. Buka cPanel -> **Manage MySQL Databases**.
2. Buat database khusus production (mis. `<USER>_wasana_prod`) berkarakter `utf8mb4_unicode_ci`.
3. Buat user MySQL khusus dengan password kuat acak (**jangan** memakai credential root atau credential lokal Laragon).
4. Hubungkan user ke database dengan privilege yang dibutuhkan (`ALL PRIVILEGES` pada database tersebut atau minimal `SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX, DROP, REFERENCES`).
5. Jangan pernah mencatat password database di Git maupun chat; masukkan hanya ke `/home/<CPANEL_USER>/wasana/backend/.env`.

### 4.4 Subdomain, Document Root, & SSL
1. Buka cPanel -> **Domains**.
2. Edit `api.wasana.web.id` -> **Document Root** -> arahkan ke `/home/<CPANEL_USER>/wasana/backend/public`.
3. Buka **SSL/TLS Status** / Let's Encrypt dan pastikan sertifikat untuk `api.wasana.web.id` berstatus aktif & valid.
4. Aktifkan **Force HTTPS Redirect** pada `api.wasana.web.id`.

### 4.5 Storage & Cron Job
1. Jalankan dari folder `backend/`:
   ```bash
   php artisan storage:link
   ```
2. Pastikan permission `storage` dan `bootstrap/cache` mengizinkan PHP menulis (`chmod -R 755 storage bootstrap/cache`, atau `775` jika diperlukan group write) tanpa memberi akses eksekusi skrip di `storage/app/public`.
3. Tambahkan 1 cron job harian melalui cPanel -> **Cron Jobs** (misal `0 2 * * *` zona waktu `Asia/Jakarta` / sesuaikan jam server) untuk membersihkan token Sanctum yang kedaluwarsa:
   ```bash
   <PATH_PHP_83> /home/<CPANEL_USER>/wasana/backend/artisan sanctum:prune-expired --hours=24 >> /dev/null 2>&1
   ```
4. Biarkan `QUEUE_CONNECTION=sync` (tidak membutuhkan cron/worker daemon background `queue:work`).

---

## 5. Troubleshooting Umum AnymHost Shared Hosting

| Gejala | Penyebab Umum | Penanganan Aman |
|---|---|---|
| `composer install` gagal karena PHP `< 8.3` | Binary `php` default CLI berbeda dengan Web PHP Selector | Temukan path PHP 8.3 (`/opt/alt/php83/usr/bin/php` atau `/usr/local/bin/ea-php83`) dan jalankan Composer/Artisan dengan path penuh |
| Endpoint terautentikasi selalu membalas `401 Unauthenticated` meski Bearer token benar | Header `Authorization` terpotong sebelum masuk PHP | Pastikan [backend/public/.htaccess](../backend/public/.htaccess) berada di Document Root dan memiliki rule `RewriteRule .* - [E=HTTP_AUTHORIZATION:%{HTTP:Authorization}]` |
| Upload gambar paket `<= 5 MB` gagal dengan HTTP `413` | `upload_max_filesize` (default `2M`) atau `post_max_size` di PHP Selector terlalu kecil | Naikkan di cPanel **Select PHP Version -> Options** (`upload_max_filesize=16M`, `post_max_size=20M`) |
| URL media `/storage/packages/...` mengembalikan `403 Forbidden` | Symlink `public/storage` tidak cocok pemilik atau `SymLinksIfOwnerMatch` | Pastikan symlink dibuat oleh user SSH cPanel yang sama dengan `php artisan storage:link` dan folder `storage/app/public` ber-permission `755` (`644` untuk file) |
| `http://api.wasana.web.id` tidak otomatis redirect ke `https://` | Opsi **Force HTTPS Redirect** cPanel masih nonaktif | Aktifkan Force HTTPS Redirect di cPanel Domains (atau tambahkan rule redirect HTTPS di `.htaccess` bila Force HTTPS tidak tersedia) |
| `SQLSTATE[HY000] [2002]` saat `php artisan migrate` | `DB_HOST` di shared MySQL CageFS | Coba `DB_HOST=127.0.0.1` terlebih dahulu; jika ditolak socket CageFS, uji `DB_HOST=localhost` |
