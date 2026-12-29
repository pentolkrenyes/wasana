# Environment Audit — WASANA Mobile

Tanggal audit: `2026-12-29` (`Asia/Jakarta`)
Fase: **PHASE 0 — Discovery, Audit Repository, dan Technical Plan**

---

## 1. Audit Struktur Repository

Lokasi workspace: `c:\Users\USER\Documents\Alam\Kuliah\wasana app`

| Item | Status | Keterangan |
|---|---|---|
| Git repository | Ada | Branch aktif `main`, sinkron dengan `origin/main` pada commit `240de0b596dcfa009f2a2fa926553b20c83c3fbe` (`Initial commit`) |
| `.gitattributes` | Ada (tracked) | Berisi `* text=auto` |
| `AGENTS.md` | Ada (untracked) | Dokumen instruksi utama proyek (1.998 baris) |
| `.gitignore` | Belum ada | Akan dibuat pada PHASE 1 |
| `README.md` | Belum ada | Akan dibuat pada PHASE 1 |
| `backend/` | Belum ada | Project Laravel akan dibuat pada PHASE 1 |
| `mobile/` | Belum ada | Project Flutter akan dibuat pada PHASE 1 |
| `docs/` | Dibuat pada PHASE 0 | Berisi `environment-audit.md`, `development.md`, dan `progress.md` |
| File `.env` / secret | Tidak ada | Repository bersih dari credential |

---

## 2. Audit Kebutuhan Teknologi

### 2.1 Lingkungan Terverifikasi (Input User + Audit Langsung)

| Komponen | Hasil Verifikasi | Sumber |
|---|---|---|
| Sistem Operasi | Windows 11 | Hasil verifikasi awal user |
| Git | `2.37.3.windows.1` | Terverifikasi (`git --version`) |
| PHP | `8.3.30` (CLI, ZTS VC 2019 x64, `C:\laragon\bin\php\php\php.exe`) | Terverifikasi (`php -v`) |
| Konfigurasi PHP | `C:\laragon\bin\php\php\php.ini` | Terverifikasi (`php --ini`) |
| Composer | `2.9.7` (`2026-04-14 13:31:52`) | Terverifikasi (`composer --version`) |
| MySQL Client (Laragon) | `8.0.30` (`C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysql.exe`) | Terverifikasi (`mysql --version`) |
| Node.js / npm (Laragon) | Tersedia (`C:\laragon\bin\nodejs\node.exe`, `npm.ps1`) | Terverifikasi (`Get-Command`) |
| Flutter | `3.50.4` | Hasil verifikasi user |
| Dart | `3.14.4` | Hasil verifikasi user |
| Android SDK | `36.0.0`, licenses accepted | Hasil verifikasi user |
| JDK | Android Studio JDK tersedia | Hasil verifikasi user |
| Browser | Chrome tersedia | Hasil verifikasi user |
| Visual Studio | Tidak terpasang / tidak diperlukan (target Android & iOS) | Hasil verifikasi user |

### 2.2 Pemeriksaan Ekstensi PHP (`php -m`)

Ekstensi yang aktif dan terverifikasi pada `PHP 8.3.30`:

- Wajib untuk Laravel & Sanctum: `bcmath`, `ctype`, `curl`, `dom`, `fileinfo`, `filter`, `hash`, `json`, `mbstring`, `openssl`, `pcre`, `PDO`, `pdo_mysql`, `session`, `tokenizer`, `xml`, `xmlreader`, `xmlwriter`, `zlib`
- Tambahan yang tersedia: `calendar`, `exif`, `gd`, `iconv`, `intl`, `libxml`, `mysqli`, `mysqlnd`, `pdo_sqlite`, `Phar`, `random`, `readline`, `Reflection`, `SimpleXML`, `SPL`, `sqlite3`, `standard`, `xsl`, `zip`

Kesimpulan PHP: seluruh ekstensi yang dibutuhkan oleh Laravel (11.x / 12.x), Laravel Sanctum, dan koneksi MySQL (`pdo_mysql`) sudah aktif.

---

## 3. Audit Laragon dan Koneksi MySQL

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| Direktori `C:\laragon` | Ada (`True`) | Instalasi Laragon terdeteksi |
| Binary MySQL | Ada | `C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysql.exe` (`Ver 8.0.30`) |
| Konfigurasi `my.ini` | Terbaca | `port=3306`, `datadir="C:/laragon/data/mysql-8"` |
| Proses `laragon` / `mysqld` | **Tidak berjalan** | `Get-Process mysqld,laragon` tidak menemukan proses aktif |
| Port `127.0.0.1:3306` | **Tidak terbuka** | `netstat -ano` tidak menemukan listener di port `3306` |
| Koneksi MySQL CLI | **Gagal** | `mysql -h 127.0.0.1 -P 3306 -u root --connect-timeout=3 -e "..."` -> `ERROR 2003 (HY000): Can't connect to MySQL server on '127.0.0.1:3306' (10061)` |

Catatan akses sandbox pada Windows:
- Dalam mode sandbox standar, `Get-Service` tidak dapat membuka Service Control Manager dan akses langsung ke beberapa file root Laragon (`C:\laragon\laragon.exe`, `C:\laragon\usr\laragon.ini`) ditolak (`Access is denied`).
- Pengecekan ulang langsung ke host (`BypassSandbox`) tetap memastikan bahwa `laragon` dan `mysqld` memang belum dijalankan serta port `3306` belum listening.

---

## 4. Kekurangan dan Blocker Environment

1. **Layanan MySQL Laragon belum aktif (Blocker untuk verifikasi DB):**
   - Server MySQL 8.0.30 belum berjalan di port `3306`.
   - **Tindakan yang diperlukan:** Pemilik proyek perlu membuka **Laragon** dan menekan **Start All** (atau menjalankan service MySQL) sebelum pengujian koneksi database pada PHASE 1 dan migrasi pada PHASE 2.
2. **Build iOS tidak tersedia pada Windows 11:**
   - Tidak tersedia macOS, Xcode, iOS SDK, dan CocoaPods.
   - **Dampak:** Source code iOS tetap disiapkan sesuai `AGENTS.md`, tetapi kompilasi simulator, archive, dan signing iOS harus dijalankan di perangkat macOS yang kompatibel (PHASE 14).
3. **`adb` dan `emulator` tidak berada pada `PATH` shell default:**
   - Perintah `Get-Command adb,emulator` tidak menemukannya di `PATH` sistem saat ini (umumnya berada di `%LOCALAPPDATA%\Android\Sdk\platform-tools` dan `emulator`).
   - **Dampak:** Saat pengujian aplikasi Android di PHASE 1 / PHASE 8 / PHASE 13, perlu dipastikan Android device fisik atau emulator tersedia dan terdeteksi oleh Flutter (`flutter devices`).
4. **Akses jaringan saat instalasi dependency:**
   - Sandbox terminal memblokir jaringan keluar secara default, sehingga perintah instalasi package (`composer create-project`, `composer require`, `flutter pub get`) di PHASE 1 memerlukan izin eksekusi dengan akses jaringan.
