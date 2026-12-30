# Roadmap Distribusi Publik & Sistem Pembaruan Versi — WASANA Mobile (Rencana PHASE 16)

Dokumen ini merupakan rancangan teknis **PHASE 16** agar **WASANA Mobile** dapat dibagikan oleh pemilik proyek kepada teman-teman dan pengguna akhir untuk diunduh, dipasang mandiri tanpa Flutter/Android Studio, serta menerima pembaruan versi secara teratur.

> [!IMPORTANT]
> Dokumen ini adalah **rencana arsitektur untuk fase berikutnya**. Tidak ada publikasi Google Play, Apple App Store, atau distribusi paket aplikasi kepada pengguna publik yang dijalankan pada PHASE 15 sebelum memperoleh persetujuan eksplisit pemilik proyek.

---

## 1. Strategi Distribusi Android (Prioritas Utama)

Target utama adalah menyediakan tautan unduhan resmi agar teman-teman pemilik proyek dapat memasang aplikasi WASANA dengan mudah di perangkat Android mereka.

### Opsi A — Google Play Store (Rekomendasi Utama Jangka Panjang)

Menawarkan instalasi satu ketuk terpercaya (tanpa peringatan *"Unknown Sources"*), kompatibilitas perangkat optimal, dan manajemen pembaruan versi terstruktur.

1. **Akun & Kepemilikan:** Pemilik proyek membuat akun **Google Play Console** pribadi/organisasi setelah menyetujui biaya pendaftaran resmi Google.
2. **Identitas & Signing Tetap:**
   - Pertahankan Application ID final **`com.wasana.wasana_mobile`**.
   - Gunakan artefak rilis **`app-release.aab`** (Android App Bundle).
   - Aktifkan **Play App Signing** dengan menjaga kunci upload eksisting (`wasana_upload` di luar repository; **jangan mengganti signing key**).
3. **Persyaratan Store Listing:** Siapkan deskripsi aplikasi (Bahasa Indonesia), ikon resmi `512×512` (dari aset `wasana_icon_rounded.webp` / versi non-alpha Play Console), feature graphic `1024×500`, minimal 2–8 screenshot layar nyata Android, halaman **Privacy Policy URL** resmi (mis. di `https://wasana.web.id/privacy`), kontak dukungan resmi, dan kuesioner Data Safety / Content Rating.
4. **Jalur Rilis Bertahap (Sebelum Publikasi Penuh):**
   - **Tahap 1 — Internal Testing:** Bagikan link opt-in Google Play ke teman-teman terdekat (maksimal 100 penguji, proses review cepat) untuk uji instalasi langsung dari Play Store.
   - **Tahap 2 — Closed Testing:** Perluas ke daftar email tester tertutup (perhatikan ketentuan Google Play saat itu untuk akun developer personal baru yang mensyaratkan jumlah penguji & durasi opted-in sebelum akses produksi).
   - **Tahap 3 — Production Release:** Terbitkan untuk publik secara luas hanya setelah seluruh syarat lolos dan pemilik proyek menyetujui peluncuran.

### Opsi B — Direct APK Download (Alternatif Cepat Tanpa Play Store)

Cocok bila pemilik proyek ingin membagikan langsung dalam lingkup teman sangat terbatas sebelum akun Play Console aktif, atau sebagai saluran penguji internal cepat.

1. **Hosting File Resmi:** Unggah file **`app-release.apk`** yang sudah ditandatangani dengan upload keystore resmi WASANA ke URL HTTPS domain resmi pemilik (mis. `https://wasana.web.id/download/wasana-mobile.apk`) disertai catatan versi dan checksum `SHA-256`.
2. **Langkah Pengguna Saat Memasang:** Pengguna mengunduh `.apk` lewat browser, lalu menyetujui izin *"Install unknown apps"* pada browser/File Manager perangkat masing-masing (karena bukan melalui Play Store).
3. **Keterbatasan Pembaruan Manual:** Pembaruan APK mengharuskan pengguna mengunduh ulang file `.apk` versi terbaru dan menekan *Update/Install* secara manual. **Tidak ada mekanisme silent APK installation otomatis** tanpa interaksi pengguna (dilarang oleh kebijakan keamanan Android standar dan tidak boleh dijanjikan ke pengguna).

### Perbandingan & Rekomendasi

| Aspek | Google Play Store (Opsi A — Direkomendasikan) | Direct APK Download (Opsi B — Alternatif) |
|---|---|---|
| Kepercayaan & UX Pasang | Tinggi (instalasi langsung dari Play Store tanpa izin *unknown sources*) | Perlu izin *Install unknown apps* di HP penerima |
| Pembaruan Versi | Otomatis terkelola oleh Play Store (mengikuti setelan HP pengguna) | Pengguna mengunduh & memasang APK baru secara manual |
| Ukuran Unduhan | Lebih kecil (~AAB dioptimasi per arsitektur CPU/layar oleh Play) | Penuh (~56 MB APK universal) |
| Syarat & Waktu Siap | Akun Google Play Console, aset store listing, Privacy Policy, & verifikasi Play review | Bisa disiapkan segera di server HTTPS WASANA |

---

## 2. Rancangan Sistem Pembaruan Versi & Automatic Updates

### 2.1 Aturan Rilis Versi Baru

1. Naikkan versi pada `mobile/pubspec.yaml` (`version: <versionName>+<versionCode>`), misalnya dari `1.0.0+1` ke `1.0.1+2` atau `1.1.0+3`. **`versionCode` wajib selalu naik** pada setiap build yang dirilis.
2. **Pertahankan signing key** (`wasana_upload` / Play App Signing) secara konsisten; penggantian key akan membuat update gagal menimpa aplikasi lama dan memaksa uninstall.
3. Bangun artefak baru (`flutter build appbundle --release` untuk Play Store atau `flutter build apk --release` untuk direct download) dan terbitkan melalui jalur rilis resmi.

### 2.2 Perilaku Pembaruan Otomatis & Pertimbangan In-App Update

- **Pembaruan Google Play:** Setelah rilis dipublikasikan ke Play Store (termasuk track *Internal/Production*), distribusi pembaruan otomatis tunduk pada **pengaturan auto-update Play Store pada perangkat masing-masing pengguna** dan propagasi server Google Play. Jangan menjanjikan pembaruan langsung muncul seketika atau terpasang paksa di luar kendali sistem operasi.
- **Rancangan Pengecekan Versi Ringan di Aplikasi (Opsional PHASE 16):**
  - Tambahkan endpoint publik ringan backend `GET /api/v1/app-version` (atau kunci publik pada `GET /api/v1/settings`) yang mengembalikan:
    - `android_latest_version_code`, `android_latest_version_name`, `android_min_supported_version_code`
    - `ios_latest_build_number`, `ios_min_supported_build_number`
    - `release_notes` (ringkasan perubahan Bahasa Indonesia)
    - `android_update_url` / `ios_update_url`
  - **Graceful Handling:** Jika pengecekan versi gagal, timeout, atau server sedang tidak terjangkau, aplikasi **tetap berjalan normal** tanpa crash atau memblokir pengguna.
  - **Soft Update Prompt (Default):** Jika `currentVersionCode < latestVersionCode`, tampilkan banner/dialog informatif opsional dengan tombol menuju Play Store / halaman unduh resmi agar pengguna memilih untuk memperbarui.
  - **Force Update (Hanya Kondisi Kritis):** Mekanisme penahanan akses ketika `currentVersionCode < minSupportedVersionCode` hanya diaktifkan pada kondisi darurat (mis. celah keamanan fatal atau perubahan kontrak API yang tidak kompatibel ke belakang) setelah alur UX disetujui pemilik proyek.
  - Pada Android via Play Store, dapat dipertimbangkan integrasi **Android In-App Updates API** (`in_app_update`) saat aplikasi sudah dipublikasikan di Play Store, sedangkan untuk jalur Direct APK cukup membuka tautan unduhan HTTPS resmi (dilarang membuat mekanisme pemasangan APK diam-diam).

---

## 3. Roadmap Distribusi iOS (TestFlight & App Store)

Setelah blocker iOS pada PHASE 14 terselesaikan:

1. **Prasyarat Wajib:** Tersedianya Mac dengan **macOS Sequoia 15.6+** dan **Xcode 26+** (atau layanan macOS CI yang disetujui pemilik), **Apple Developer Program** aktif, konfirmasi Bundle Identifier final (`com.wasana.wasanaMobile`), URL Privacy Policy & Support resmi, serta aset ikon non-alpha & screenshot iOS.
2. **Distribusi Uji Coba (TestFlight):**
   - Bangun archive rilis (`flutter build ipa --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id`).
   - Unggah ke App Store Connect via Xcode Organizer / Apple Transporter dan bagikan tautan undangan **TestFlight** kepada teman/penguji pengguna iPhone (pembaruan TestFlight otomatis diinformasikan oleh aplikasi TestFlight Apple).
3. **Distribusi Publik (App Store Release) & Pembaruan:**
   - Ajukan review App Store Connect beserta akun demo non-produksi & App Review Notes.
   - Setelah disetujui Apple, pembaruan versi iOS didistribusikan dan diperbarui secara otomatis melalui **Apple App Store** sesuai pengaturan pembaruan perangkat pengguna.

---

## 4. Opsi Windows Desktop (`.exe` / `.msix` — Terpisah dari Aplikasi Mobile)

Sebagai klarifikasi teknis atas pertanyaan pemilik mengenai file **`.exe`**:

- File **`.exe` adalah format aplikasi untuk PC/Laptop Windows Desktop**, **bukan** format installer untuk ponsel Android (Android memakai `.apk` atau `.aab`, dan iPhone memakai `.ipa`).
- Proyek saat ini ditargetkan khusus untuk platform mobile **Android dan iOS** sesuai `AGENTS.md`, sehingga build `.exe` belum diaktifkan dan tidak disarankan mengganti proyek mobile menjadi aplikasi Windows tanpa kebutuhan bisnis nyata dan persetujuan pemilik.
- Jika di masa depan Admin WASANA membutuhkan aplikasi pengelola booking khusus di laptop Windows dalam bentuk `.exe` / `.msix`:
  1. Aktifkan target Flutter Windows (`flutter create --platforms=windows .` setelah audit layout responsif layar desktop & `flutter_secure_storage_windows` / `image_picker_windows`).
  2. Siapkan toolchain **Visual Studio with Desktop development with C++** pada Windows.
  3. Lakukan build (`flutter build windows --release`) dan kemas menggunakan installer Windows (`.exe` via **Inno Setup / NSIS**, atau **`.msix`** untuk kemudahan update terstandar), opsional disertai sertifikat Windows Authenticode Code Signing agar tidak memicu peringatan SmartScreen.
  4. Rancang saluran pembaruan Windows (MSIX App Installer, Microsoft Store, atau pemeriksa rilis HTTPS resmi yang meluncurkan installer secara eksplisit).
