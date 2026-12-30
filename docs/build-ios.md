# Panduan Build iOS & App Store Preparation — WASANA Mobile

Dokumen ini merangkum hasil audit konfigurasi iOS, persyaratan resmi Apple & Flutter, persiapan distribusi App Store Connect, serta prosedur build Simulator/Archive/IPA untuk aplikasi **WASANA Mobile** (**PHASE 14**).

> [!IMPORTANT]
> **Status Build iOS Saat Ini:** `Partially Completed` (**Build & Signing iOS `Blocked`**). Seluruh persiapan konfigurasi source code iOS, validasi API production HTTPS, unit/widget test Flutter (`63/63 PASS`), dan dokumentasi rilis telah selesai pada host Windows 11, namun kompilasi Simulator/Archive/IPA serta uji fisik iPhone belum dapat dijalankan karena tidak tersedia macOS + Xcode kompatibel dan Apple Developer Account.

---

## 1. Persyaratan macOS & Evaluasi Kompatibilitas Perangkat

Berdasarkan dokumentasi resmi Apple Developer (`developer.apple.com` & `support.apple.com/en-us/108052`), unggahan aplikasi ke **App Store Connect** mulai **28 April 2026** wajib dibangun menggunakan **Xcode 26 atau lebih baru** dengan **iOS 26 SDK**.

| Komponen | Persyaratan Resmi App Store Connect | Kondisi Saat Ini | Status |
|---|---|---|---|
| Host OS Build | **macOS Sequoia 15.6+** (untuk Xcode 26.0–26.3) atau **macOS Tahoe 26.2+** (untuk Xcode 26.4+) | Host development aktif: **Windows 11** | **Blocked** |
| Perangkat Mac Pemilik Proyek | Mac kompatibel macOS Sequoia / Tahoe & ruang kosong memadai (~40–60 GB untuk Xcode 26, iOS SDK, Simulator, DerivedData) | **MacBook Pro 2015** (`16 GB RAM`, `128 GB SSD`, dukungan resmi Apple maks **macOS Monterey 12**) | **Tidak Kompatibel** |

**Ketentuan keselamatan perangkat:**
- Jangan memaksakan instalasi macOS tidak didukung (*patcher* seperti OpenCore Legacy Patcher) maupun menginstal Xcode yang tidak kompatibel pada MacBook Pro 2015 tanpa persetujuan eksplisit pemilik proyek.
- Jangan menghapus atau memformat data Mac.

---

## 2. Versi Xcode

- **Persyaratan minimum App Store Connect (mulai 28 April 2026):** **Xcode 26 atau lebih baru** (`iOS 26 SDK` / Swift 6.2+, mendukung target runtime mulai iOS 15+).
- **Konfigurasi proyek existing ([Runner.xcodeproj/project.pbxproj](../mobile/ios/Runner.xcodeproj/project.pbxproj) & [Runner.xcscheme](../mobile/ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme)):**
  - `LastUpgradeVersion = 1510`
  - `IPHONEOS_DEPLOYMENT_TARGET = 15.0`
  - `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone dan iPad)
  - `SWIFT_VERSION = 5.0`
  - Saat proyek dibuka pertama kali di Xcode pada macOS target, jalankan pembaruan proyek hanya bila diperlukan dan tetap jaga `IPHONEOS_DEPLOYMENT_TARGET` minimal `15.0`.

---

## 3. Flutter dan Dart

Terverifikasi melalui `flutter --version` pada workspace saat ini:

- **Flutter SDK:** `3.50.4` (`channel stable`, revision `fd84ba6db8`)
- **Dart SDK:** `3.14.4` (constraint [pubspec.yaml](../mobile/pubspec.yaml): `sdk: ^3.14.4`)
- **App Version ([pubspec.yaml](../mobile/pubspec.yaml)):** `1.0.0+1` (`CFBundleShortVersionString = $(FLUTTER_BUILD_NAME)`, `CFBundleVersion = $(FLUTTER_BUILD_NUMBER)`)
- **Entrypoint Native:** [AppDelegate.swift](../mobile/ios/Runner/AppDelegate.swift) (`@main @objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate`) dan [SceneDelegate.swift](../mobile/ios/Runner/SceneDelegate.swift) (`FlutterSceneDelegate`).

---

## 4. CocoaPods & Swift Package Manager (Dependency Native)

- **Temuan audit ([project.pbxproj](../mobile/ios/Runner.xcodeproj/project.pbxproj) & [Package.swift](../mobile/ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Package.swift)):**
  - Proyek Flutter `3.50.4` terkonfigurasi menggunakan **Swift Package Manager (`FlutterGeneratedPluginSwiftPackage`, `swift-tools-version: 5.9`, `.iOS("15.0")`)**. Belum terdapat `mobile/ios/Podfile` maupun `Podfile.lock`.
  - Plugin native yang dipakai ([pubspec.yaml](../mobile/pubspec.yaml)): `flutter_secure_storage`, `url_launcher`, `image_picker`, serta `integration_test` (dev).
- **Langkah di macOS sebelum build:**
  1. Periksa ketersediaan CocoaPods & SPM:
     ```bash
     pod --version
     flutter pub get
     ```
  2. Apabila suatu plugin atau kebutuhan build mengaktifkan integrasi CocoaPods (`Podfile`), masuk ke `mobile/ios` dan jalankan `pod install` secara aman (jangan menghapus `Podfile.lock` tanpa alasan teknis yang terdokumentasi):
     ```bash
     cd mobile/ios
     pod install --repo-update
     ```

---

## 5. Bundle Identifier

- **Bundle Identifier terpasang saat ini ([project.pbxproj](../mobile/ios/Runner.xcodeproj/project.pbxproj)):**
  - Target utama (`Runner` — Debug/Profile/Release): **`com.wasana.wasanaMobile`**
  - Target test (`RunnerTests`): **`com.wasana.wasanaMobile.RunnerTests`**
- **Catatan komparasi:**
  - Android menggunakan `com.wasana.wasana_mobile` (garis bawah sesuai konvensi package Java/Android); iOS secara otomatis menggunakan camelCase `com.wasana.wasanaMobile`.
  - **Belum diubah tanpa persetujuan pemilik proyek.** Apabila pemilik proyek ingin menyelaraskan ke domain bisnis (mis. `id.web.wasana.mobile` atau `com.wasana.mobile`), konsekuensinya:
    - Bundle ID baru harus didaftarkan ulang sebagai App ID eksplisit di Apple Developer Portal.
    - Apabila aplikasi pernah dirilis sebelumnya, perubahan Bundle ID membuat aplikasi dianggap sebagai app record baru di App Store Connect dan memutus migrasi Keychain (`flutter_secure_storage`).

---

## 6. Display Name & Asset iOS

- **Display Name ([Info.plist](../mobile/ios/Runner/Info.plist)):** `CFBundleDisplayName` = **`WASANA`** (`CFBundleName` = `wasana_mobile`).
- **Hasil Audit Asset Katalog:**
  - **App Icon ([AppIcon.appiconset/Contents.json](../mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json)):** Seluruh ukuran iPhone, iPad, dan `1024x1024` `ios-marketing` lengkap. Terverifikasi `Icon-App-1024x1024@1x.png` berukuran `1024x1024` dengan format `Format24bppRgb` (tanpa saluran alpha/transparansi — memenuhi aturan App Store Connect), **namun masih berupa ikon template bawaan Flutter**.
  - **Launch Screen ([LaunchScreen.storyboard](../mobile/ios/Runner/Base.lproj/LaunchScreen.storyboard) & [LaunchImage.imageset](../mobile/ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json)):** `LaunchImage.png` masih berupa placeholder `1x1` (`Format32bppArgb`) di atas latar putih hingga `SplashScreen` Flutter (`#100E0B`) tampil.
- **Tindakan sebelum rilis App Store:** Serahkan aset ikon resmi WASANA `1024x1024` PNG **tanpa transparansi (RGB opaque)** dan aset gambar Launch Screen resmi agar dapat diganti pada `Assets.xcassets` sebelum build rilis.

---

## 7. Konfigurasi Production API

Konfigurasi di [app_config.dart](../mobile/lib/core/config/app_config.dart) & [api_client.dart](../mobile/lib/core/network/api_client.dart) berlaku identik untuk Android dan iOS:

- **Base URL:** `--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id` otomatis dinormalisasi ke **`https://api.wasana.web.id/api/v1`** tanpa duplikasi `/api/v1` (terverifikasi lewat unit test `TargetPlatform.iOS` di [app_config_and_network_test.dart](../mobile/test/core/config/app_config_and_network_test.dart)).
- **Keamanan Jaringan & ATS:**
  - Mode `production` maupun `--release` (`kReleaseMode`) menolak URL kosong dan URL non-HTTPS (`StateError`).
  - [Info.plist](../mobile/ios/Runner/Info.plist) **tidak** menyertakan `NSAllowsArbitraryLoads`, sehingga Apple App Transport Security (ATS) aktif menegakkan koneksi HTTPS secara ketat.
  - Token Laravel Sanctum disimpan pada **iOS Keychain** via `FlutterSecureStorage` ([secure_storage_service.dart](../mobile/lib/core/storage/secure_storage_service.dart)), dengan timeout Dio `connect 15s`, `receive 20s`, `send 20s`.
  - `SafeLoggingInterceptor` ([api_interceptors.dart](../mobile/lib/core/network/api_interceptors.dart)) nonaktif pada mode release/production.

---

## 8. Audit Permission iOS (`Info.plist`)

Audit menyeluruh terhadap [Info.plist](../mobile/ios/Runner/Info.plist) dan pemakaian plugin aktual di `mobile/lib/`:

| Kunci `Info.plist` / Fitur | Status | Alasan Teknis |
|---|---|---|
| `NSPhotoLibraryUsageDescription` | **Tersedia & Valid** | Dipakai oleh `AdminImagePickerService` ([package_image_picker_service.dart](../mobile/lib/features/admin/packages/data/package_image_picker_service.dart)) melalui `ImagePicker().pickImage(source: ImageSource.gallery)` saat admin mengunggah foto paket. Pesan: *"Digunakan oleh admin WASANA untuk memilih foto paket layanan dari galeri."* |
| `ITSAppUsesNonExemptEncryption` | **Ditambahkan (`false`)** | Aplikasi hanya memakai TLS/HTTPS standar OS dan iOS Keychain standar (tanpa kriptografi proprietary), sehingga App Store Connect/TestFlight tidak tertahan dialog Export Compliance manual pada setiap build. |
| `NSCameraUsageDescription` | **Tidak ditambahkan** | Aplikasi hanya memakai `ImageSource.gallery`, tidak memanggil `ImageSource.camera`. |
| `NSMicrophoneUsageDescription`, `NSLocation*`, Push Notification (`aps-environment`) | **Tidak ditambahkan** | Bukan bagian MVP dan tidak digunakan oleh source code aplikasi. |
| WhatsApp Deep Link (`url_launcher`) | **Siap tanpa custom scheme** | [whatsapp_launcher.dart](../mobile/lib/core/utils/whatsapp_launcher.dart) membuka Universal Link HTTPS `https://wa.me/<nomor>?text=...` dengan `LaunchMode.externalApplication` (tidak memanggil `canLaunchUrl('whatsapp://')`, sehingga `LSApplicationQueriesSchemes` tidak wajib). |

---

## 9. Signing & Apple Developer Account

- **Konfigurasi saat ini ([project.pbxproj](../mobile/ios/Runner.xcodeproj/project.pbxproj)):** `CODE_SIGN_STYLE = Automatic;` tanpa `DEVELOPMENT_TEAM` tetap.
- **Status:** **Belum terkonfigurasi** karena belum ada Apple Developer Account berbayar (`$99/tahun` untuk TestFlight/App Store) dan belum dijalankan di Xcode pada macOS.
- **Keamanan Repository:** Seluruh artefak signing sensitif (`*.p8`, `*.p12`, `*.cer`, `*.mobileprovision`, `*.ipa`, `*.xcarchive/`) telah diblokir pada [.gitignore](../.gitignore). Jangan pernah menyimpan sertifikat, private key, maupun password Apple ID ke repository atau log terminal.

---

## 10. Provisioning (Untuk Dilakukan di macOS Saat Akun Siap)

1. Masuk dengan Apple ID Developer Team secara lokal di **Xcode -> Settings -> Accounts** (jangan memasukkan password lewat CLI/chat).
2. Daftarkan Bundle ID eksplisit (mis. `com.wasana.wasanaMobile` setelah disetujui) di **Apple Developer -> Certificates, Identifiers & Profiles -> Identifiers** tanpa capability tambahan di luar default kecuali dibutuhkan di masa depan.
3. Pada `mobile/ios/Runner.xcworkspace`, pilih target **Runner -> Signing & Capabilities**, aktifkan **Automatically manage signing**, lalu pilih **Team** resmi WASANA agar Xcode membuat Apple Development/Distribution Certificate dan Provisioning Profile secara aman.

---

## 11. Build iOS Simulator (Untuk Dijalankan pada macOS Kompatibel)

Setelah berada di macOS dengan Xcode 26+ dan iOS Simulator terinstal:

```bash
# 1. Audit lingkungan macOS
sw_vers
uname -m
system_profiler SPHardwareDataType
df -h
xcodebuild -version
xcode-select -p
xcodebuild -showsdks
flutter --version
flutter doctor -v
pod --version
xcrun simctl list devices available

# 2. Validasi dan build simulator
cd mobile
flutter pub get
flutter analyze
flutter test
flutter build ios --simulator --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id
```

Jika ingin menjalankan uji interaktif di Simulator, buka Simulator terlebih dahulu (`open -a Simulator`) lalu jalankan `flutter run -d <SIMULATOR_ID> --dart-define=API_BASE_URL=https://api.wasana.web.id`.

---

## 12. Build Archive Release (Xcode)

Pastikan target bundle terhubung dengan Apple Developer Team pada `mobile/ios/Runner.xcworkspace`:

```bash
cd mobile
flutter build ios --release --no-codesign --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id
```

Atau langsung membuka workspace untuk `Product -> Archive` di Xcode:

```bash
open mobile/ios/Runner.xcworkspace
```

Simpan `.xcarchive` hanya secara lokal (ter-ignore oleh `.gitignore`) dan periksa bundle version `1.0.0` / build `1` serta skema **Release**.

---

## 13. Build IPA (Release Candidate Distribusi)

Jika Apple Distribution Signing & Provisioning sudah aktif di Xcode / Apple Developer Portal:

```bash
cd mobile
flutter build ipa --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id
```

- **Lokasi output IPA:** `mobile/build/ios/ipa/*.ipa`
- **Lokasi output xcarchive:** `mobile/build/ios/archive/Runner.xcarchive`
- Upload ke App Store Connect dapat dilakukan via **Xcode Organizer** atau aplikasi Apple **Transporter** hanya setelah memperoleh persetujuan pemilik proyek.

---

## 14. App Store Connect Preparation Checklist

Daftar persiapan metadata ( **jangan buat record, mengunggah binary, mengundang TestFlight, atau menekan Submit for Review tanpa persetujuan pemilik proyek** ):

| Item App Store Connect | Status / Kandidat Nilai | Keterangan / Tindakan Pemilik Proyek |
|---|---|---|
| Nama Aplikasi | `WASANA` | Sesuai brand & `CFBundleDisplayName` |
| Bundle Identifier | Kandidat existing: `com.wasana.wasanaMobile` | Konfirmasi final & daftarkan di Apple Developer Portal |
| SKU | Kandidat: `wasana-mobile-ios-001` | Identifier unik internal App Store Connect |
| Kategori Utama / Sekunder | `Lifestyle` / `Business` | Sesuai layanan wedding organizer & manajemen booking |
| Subtitle (maks 30 karakter) | Kandidat: `Wedding Organizer & Booking` | Opsional, periksa kembali preferensi marketing |
| Deskripsi & Tagline | Mengacu profil resmi WASANA + *"Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami."* | Jelaskan fitur katalog paket, galeri, pengajuan & pantau status booking |
| Keywords (maks 100 karakter) | Kandidat: `wedding,organizer,pernikahan,paket,booking,wasana,event,acara` | Sesuaikan target pasar Indonesia |
| Privacy Policy URL | **Wajib disiapkan pemilik proyek** (`https://wasana.web.id/...`) | **Belum tersedia.** Halaman web resmi berisi kebijakan privasi wajib aktif sebelum submit review |
| Support URL | **Wajib disiapkan pemilik proyek** (`https://wasana.web.id` / kontak resmi) | Wajib aktif dan dapat diakses publik oleh Apple Reviewer |
| App Screenshots | **Belum diambil** | Wajib ambil screenshot asli iPhone (`6.9"` / `6.7"` / `6.5"`) & iPad (`13"` jika `TARGETED_DEVICE_FAMILY="1,2"` tetap mempertahankan iPad) setelah build Simulator/iPhone |
| Age Rating | `4+` (estimasi fitur katalog & booking tanpa UGC terbuka/judi/kekerasan) | Verifikasi kuesioner resmi di App Store Connect |
| App Privacy Details | Data dikumpulkan & tertaut ke akun (`User Content` / `Contact Info`): Nama, Nomor WhatsApp, Email (opsional), Data acara booking, Foto paket (khusus Admin); tidak ada tracking iklan (`NSPrivacyTracking = false`) | Pastikan konsisten dengan Privacy Policy URL resmi |
| Export Compliance | `ITSAppUsesNonExemptEncryption = false` | Sudah disetel di [Info.plist](../mobile/ios/Runner/Info.plist) |
| App Review Notes | Sediakan **akun demo Customer & Admin non-produksi/uji aman** + penjelasan bahwa pembayaran belum diproses di dalam aplikasi (konsultasi/tindak lanjut eksternal sesuai MVP) | Hindari penggunaan data pelanggan sungguhan |

---

## 15. Troubleshooting Umum iOS Build

| Masalah | Penyebab | Solusi |
|---|---|---|
| Xcode menolak build/upload ke App Store Connect | Versi Xcode < 26 / SDK < iOS 26 setelah batas 28 April 2026 | Gunakan Mac dengan macOS Sequoia 15.6+ dan Xcode 26+ |
| `Assets.xcassets`: *App Icon cannot contain an alpha channel* | PNG icon memiliki transparansi / RGBA | Ekspor ikon `1024x1024` sebagai RGB opaque tanpa alpha |
| App Store Connect menampilkan *Missing Compliance* terus-menerus | Tidak ada `ITSAppUsesNonExemptEncryption` | Pastikan `<key>ITSAppUsesNonExemptEncryption</key><false/>` ada di `Info.plist` |
| Konflik plugin native saat pertama build di macOS | Cache SPM / CocoaPods belum tersinkron | Jalankan `flutter clean && flutter pub get`; bila memakai CocoaPods jalankan `pod install --repo-update` di `mobile/ios` |
| `No valid code signing certificates were found` | Belum ada Team / Apple Developer Account aktif | Pilih Team di Xcode `Signing & Capabilities` -> Automatic Signing |
| Penolakan review terkait WhatsApp / galeri | Deskripsi permission tidak jelas atau deep link error | Pastikan `NSPhotoLibraryUsageDescription` akurat & tombol WhatsApp memakai `https://wa.me/...` yang teruji pada perangkat iOS |

---

## 16. Blocker Saat Ini & Alternatif Build yang Direkomendasikan

1. **Blocker Terverifikasi:**
   - Workspace aktif berjalan di **Windows 11** (tidak mendukung Xcode).
   - Perangkat **MacBook Pro 2015 (16 GB RAM, 128 GB SSD)** secara resmi hanya mendukung maksimal **macOS Monterey (12)** dan tidak mendukung **macOS Sequoia 15.6+ / Xcode 26+** yang diwajibkan Apple untuk App Store Connect mulai **28 April 2026**, serta berkapasitas SSD terlalu sempit untuk Xcode modern + Simulator + DerivedData.
   - Belum ada **Apple Developer Account** aktif untuk signing & provisioning distribusi serta belum tersedia iPhone uji di lingkungan kerja.
2. **Alternatif Build yang Aman (Memerlukan Persetujuan Pemilik Proyek):**
   - **Opsi 1 — Mac Lokal Kompatibel (Disarankan bila ingin build & uji manual penuh):** Gunakan Mac dengan Apple Silicon (mis. Mac mini M2/M4 atau MacBook Apple Silicon) atau Mac Intel yang secara resmi mendukung macOS Sequoia/Tahoe dengan storage kosong minimal 60–80 GB + Xcode 26+.
   - **Opsi 2 — Layanan macOS CI/Cloud Build (Mis. Codemagic, GitHub Actions runner `macos-15`+, atau sewa Mac cloud):** Dapat membuild Simulator/Archive/IPA langsung dari repository GitHub. **Persetujuan pemilik proyek wajib diminta terlebih dahulu** bila menggunakan layanan berbayar dan **sebelum** mengunggah Apple signing secrets / App Store Connect API key ke provider CI mana pun.
