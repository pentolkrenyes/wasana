# Panduan Distribusi Direct APK & Pembaruan Otomatis — WASANA Mobile

> **Status Distribusi:** Siap Diunggah ke cPanel (Website `https://wasana.web.id/download/` saat ini mengembalikan `HTTP 404` sampai paket `distribution/website/` dan berkas APK diunggah oleh pemilik proyek).
> **Keputusan Resmi Pemilik Proyek:** Aplikasi Android WASANA didistribusikan langsung dalam format **APK** melalui **`https://wasana.web.id/download/`** (**bukan** Google Play Store, Google Play Console, maupun `.aab`).

---

## 1. Hasil Audit Domain & SSL (`wasana.web.id`)

Audit DNS dan HTTPS yang dijalankan pada **2026-12-30**:

- **`wasana.web.id`:** DNS `A` menunjuk ke `163.223.227.5` (AnymHost LiteSpeed Enterprise). `https://wasana.web.id/` aktif (`HTTP 200 OK`, TLS aktif) dan saat ini hanya menampilkan direktori standar cPanel (`cgi-bin/`, `php.ini`) tanpa website eksisting.
- **`https://wasana.web.id/download/`:** Mengembalikan `HTTP 404 Not Found` (direktori `/public_html/wasana.web.id/download/` belum diisi).
- **`wasana.my.id`:** Tidak ter-resolve di DNS publik (`curl (6) Could not resolve host`).
- **Kesimpulan:** Subdirektori **`/download/`** pada **`wasana.web.id`** aman digunakan tanpa menimpa website maupun subdomain backend **`api.wasana.web.id`**.

---

## 2. Arsitektur Distribusi Direct APK

```text
Flutter Mobile App (WASANA v1.0.1+2)
   ├── API Transaksional   ──▶ https://api.wasana.web.id/api/v1  (Sanctum Bearer Auth)
   └── Cek Pembaruan APK   ──▶ https://wasana.web.id/download/version.json (Dio terpisah, TANPA Bearer token)
                                   │
                                   ▼ (Pengguna menyetujui "Unduh Pembaruan")
                          Browser Eksternal ──▶ https://wasana.web.id/download/releases/wasana-1.0.1-2.apk
                                   │
                                   ▼
                          Android Package Installer (persetujuan eksplisit pengguna)
```

Prinsip keamanan wajib:
- Aplikasi **tidak pernah** mengirim token Sanctum ke situs unduh statis `wasana.web.id`.
- Aplikasi **tidak menggunakan** `REQUEST_INSTALL_PACKAGES` maupun *silent installation*.
- Unduhan APK dibuka di browser eksternal (`url_launcher`, `LaunchMode.externalApplication`), lalu pengguna mengetuk file APK dan menyetujui pemasangan via **Android Package Installer**.

---

## 3. Struktur Paket Website (`distribution/website/`)

| File | Fungsi |
|---|---|
| `distribution/website/index.html` | Halaman unduh responsif brand WASANA (`#F9F4EA`, `#4B2E1E`, `#C9A45C`) yang membaca `version.json` secara dinamis (`cache: 'no-store'`), menampilkan SHA-256 + tombol salin, catatan rilis, panduan singkat, dan 6 FAQ. Jika `version.json` belum tersedia, menampilkan pesan aman dan tombol WhatsApp `0858 6975 7356`. |
| `distribution/website/how-to-install.html` | Panduan langkah demi langkah pemasangan pertama, izin browser *"Izinkan dari sumber ini"*, upgrade tanpa menghapus aplikasi lama, dan troubleshooting Android. |
| `distribution/website/version.json` | Manifest rilis resmi yang diperbarui oleh `scripts/prepare-direct-apk-release.ps1`. |
| `distribution/website/.htaccess` | `Options -Indexes`, redirect HTTP -> HTTPS, header keamanan (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`), `no-cache, no-store, must-revalidate` untuk `version.json`, dan cache `immutable` untuk `releases/*.apk`. |
| `distribution/website/assets/wasana_icon_rounded.webp` | Salinan identik logo resmi WASANA dari `mobile/assets/branding/wasana_icon_rounded.webp`. |
| `distribution/website/releases/README.md` | Pengingat bahwa file biner `.apk` **tidak** dimasukkan ke repository Git. |

---

## 4. Kontrak Schema `version.json`

```json
{
  "schema_version": 1,
  "app_name": "WASANA",
  "platform": "android",
  "package_name": "com.wasana.wasana_mobile",
  "version_name": "1.0.1",
  "version_code": 2,
  "minimum_supported_version_code": 1,
  "mandatory_update": false,
  "apk_url": "https://wasana.web.id/download/releases/wasana-1.0.1-2.apk",
  "release_page_url": "https://wasana.web.id/download/",
  "sha256": "08003d06baa9a7314f27ad56520b6ccc10a617ca592dda43ad0efdea594c52af",
  "size_bytes": 59072356,
  "released_at": "2026-12-30T11:27:27+07:00",
  "release_notes": [
    "Menambahkan fitur pemeriksaan pembaruan aplikasi otomatis dan manual langsung dari WASANA.",
    "Menyediakan dukungan distribusi Direct APK resmi melalui https://wasana.web.id/download/.",
    "Peningkatan stabilitas aplikasi dan navigasi Android."
  ]
}
```

Validasi di aplikasi Flutter (`AppUpdateManifestValidator`):
- `schema_version == 1`, `app_name == "WASANA"`, `platform == "android"`, `package_name == "com.wasana.wasana_mobile"`.
- `apk_url` dan `release_page_url` wajib `HTTPS` dari domain resmi **`wasana.web.id`** (`apk_url` wajib berakhiran `.apk`).
- `sha256` wajib 64 karakter heksadesimal valid.
- `size_bytes` integer positif wajar; `released_at` ISO-8601 valid; `release_notes` daftar teks non-kosong.
- Pembaruan terdeteksi apabila `version_code > installedVersionCode` (dibaca runtime melalui `package_info_plus`).

---

## 5. Implementasi Update Checker di Flutter (`mobile/lib/features/update/`)

- `AppConfig.updateManifestUrl`: default `https://wasana.web.id/download/version.json`, dapat di-override via `--dart-define=UPDATE_MANIFEST_URL=...` (mode `release`/`production` menolak HTTP atau domain selain `wasana.web.id`).
- `AppUpdateRemoteDataSource`: instance `Dio` terpisah (`timeout 8s`) tanpa `AuthTokenInterceptor`.
- `AppUpdateRepository`: membaca versi terpasang via `package_info_plus`, membandingkan `versionCode`, menyimpan waktu pemeriksaan terakhir di `SecureStorageService`, dan membuka APK di browser eksternal via `url_launcher`.
- `AppUpdateNotifier` (`appUpdateProvider`): menyimpan state sesi sehingga dialog otomatis (`UpdateAvailableDialog`) hanya muncul **sekali per sesi** setelah splash selesai (`AppUpdateListener` di `WelcomeScreen`, `CustomerShell`, dan `AdminShell`), disertai `UpdateAvailableBannerSlot` di Beranda Customer & Dashboard Admin serta `UpdateSettingsSection` (tombol **Periksa Pembaruan**) di Profil Customer & Profil Admin.

---

## 6. Membangun & Menyiapkan Rilis APK Baru

1. Naikkan `version` pada `mobile/pubspec.yaml` (contoh dari `1.0.0+1` menjadi `1.0.1+2`).
2. Jalankan pemeriksaan & test:
   ```powershell
   cd mobile
   dart format lib test integration_test
   flutter analyze --no-pub
   flutter test --no-pub
   ```
3. Bangun APK rilis bertanda tangan resmi:
   ```powershell
   flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id
   ```
4. Jalankan skrip verifikasi & staging dari root repository:
   ```powershell
   powershell -ExecutionPolicy Bypass -File ".\scripts\prepare-direct-apk-release.ps1" -SyncWebsiteManifest
   ```
   Skrip ini memverifikasi `apksigner` (sertifikat SHA-256 wajib `18:68:EA:75:D7:EF:02:1B:55:97:FB:E3:2B:35:A8:08:9A:6E:33:0B:A3:2A:28:10:DE:68:1F:2F:76:08:91:75`), metadata `aapt2` (`com.wasana.wasana_mobile`), `versionCode` tidak turun, menghitung SHA-256 & ukuran byte aktual, menyalin APK ke `%USERPROFILE%\Documents\WASANA-Releases\wasana-<version_name>-<version_code>.apk`, dan menghasilkan `version.json`.

---

## 7. Prosedur Upload Manual ke AnymHost cPanel

1. Masuk ke cPanel **File Manager** -> `/home/<CPANEL_USER>/public_html/wasana.web.id/`.
2. Buat direktori `download`, `download/assets`, dan `download/releases` (jangan ubah atau hapus file di `/home/<CPANEL_USER>/wasana/backend/` atau `/public_html/api.wasana.web.id/`).
3. Unggah isi website ke `/public_html/wasana.web.id/download/`:
   - `.htaccess`
   - `index.html`
   - `how-to-install.html`
   - `assets/wasana_icon_rounded.webp`
4. **Urutan Wajib Saat Rilis / Update APK:**
   - **Langkah A:** Unggah file APK hasil staging (`%USERPROFILE%\Documents\WASANA-Releases\wasana-1.0.1-2.apk`) ke `/public_html/wasana.web.id/download/releases/` dan pastikan upload selesai 100%.
   - **Langkah B:** Unggah `version.json` ke `/public_html/wasana.web.id/download/version.json` **setelah** file APK tersedia agar aplikasi tidak menerima tautan yang masih `404`.
5. Verifikasi dari komputer:
   - `curl -I https://wasana.web.id/download/` -> `HTTP 200 OK`
   - `curl -s https://wasana.web.id/download/version.json` -> JSON v1.0.1 Build 2
   - `curl -I https://wasana.web.id/download/releases/wasana-1.0.1-2.apk` -> `HTTP 200 OK`, `Content-Type: application/vnd.android.package-archive`, `Content-Length: 59072356`

---

## 8. Aturan Update Tanpa Kehilangan Data & Rollback

- **Syarat Upgrade Mulus:** `applicationId` (`com.wasana.wasana_mobile`) tetap, keystore signing sama (`18:68:EA:...`), dan `versionCode` baru > terpasang. Terbukti pada uji perangkat fisik Xiaomi `2312FPCA6G`: upgrade in-place dari `1.0.0+1` ke `1.0.1+2` mempertahankan `firstInstallTime=2026-12-30 08:56:18` sambil memperbarui `versionCode=2` dan `versionName=1.0.1`.
- **Prosedur Rollback Cepat:**
  1. Jika versi terbaru bermasalah, segera kembalikan `version.json` di server ke metadata APK stabil sebelumnya dan unggah ulang.
  2. Pengguna yang belum memperbarui tidak akan lagi menerima notifikasi ke versi bermasalah.
  3. Untuk pengguna yang sudah telanjur memasang versi baru, siapkan perbaikan dengan `versionCode` lebih tinggi (`+3`) dan rilis melalui alur normal (`Android` tidak mengizinkan downgrade ke `versionCode` lebih rendah tanpa uninstall).

---

## 9. Troubleshooting Pengguna Android

- **"Izinkan aplikasi dari sumber ini":** Wajar saat memasang APK pertama kali lewat Chrome/browser; aktifkan hanya untuk browser yang digunakan lalu lanjutkan di Android Package Installer.
- **"App not installed as package appears to conflict with an existing package":** Terjadi jika sebelumnya perangkat memasang APK `debug` atau kunci signing berbeda. Hapus versi pengembangan tersebut sebelum memasang APK resmi dari `wasana.web.id/download/`.
- **Tombol "Periksa Pembaruan" gagal terhubung:** Pastikan internet aktif dan `https://wasana.web.id/download/version.json` sudah diunggah & mengembalikan HTTP 200.
