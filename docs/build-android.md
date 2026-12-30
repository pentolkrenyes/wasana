# Panduan Build, Signing, & Rilis Android — WASANA Mobile

Dokumen ini merupakan panduan resmi build debug, release signing, produksi artifact `.apk` / `.aab`, serta instalasi dan pengujian perangkat Android **WASANA Mobile** (**PHASE 13**).

---

## 1. Spesifikasi Toolchain & Konfigurasi Terverifikasi

| Komponen | Nilai / Versi Terverifikasi | Sumber Konfigurasi |
|---|---|---|
| Root Flutter | `mobile/` | [pubspec.yaml](../mobile/pubspec.yaml) |
| Flutter / Dart | `Flutter 3.50.4` (`stable`) / `Dart 3.14.4` | SDK ^3.14.4 |
| Application ID & Namespace | `com.wasana.wasana_mobile` | [build.gradle.kts](../mobile/android/app/build.gradle.kts), [MainActivity.kt](../mobile/android/app/src/main/kotlin/com/wasana/wasana_mobile/MainActivity.kt) |
| Nama Aplikasi (Launcher Label) | `WASANA` | [AndroidManifest.xml](../mobile/android/app/src/main/AndroidManifest.xml) |
| App Version | `1.0.1+2` (`versionName = 1.0.1`, `versionCode = 2`) | [pubspec.yaml](../mobile/pubspec.yaml), [local.properties](../mobile/android/local.properties) |
| Android SDK | `minSdk = 24`, `compileSdk = 36`, `targetSdk = 36` | `FlutterExtension.kt` & [build.gradle.kts](../mobile/android/app/build.gradle.kts) |
| NDK Version | `28.2.13676358` | `FlutterExtension.kt` & [build.gradle.kts](../mobile/android/app/build.gradle.kts) |
| Gradle Wrapper | `9.5.0` (`gradle-9.5.0-all.zip`) | [gradle-wrapper.properties](../mobile/android/gradle/wrapper/gradle-wrapper.properties) |
| Android Gradle Plugin (AGP) | `9.3.1` | [settings.gradle.kts](../mobile/android/settings.gradle.kts) |
| Kotlin & Java | Kotlin `2.4.20` (`JVM_17`), JDK terpasang `24.0.1` (`source/target = 17`) | [settings.gradle.kts](../mobile/android/settings.gradle.kts), [build.gradle.kts](../mobile/android/app/build.gradle.kts) |
| Production API URL | `https://api.wasana.web.id` -> ternormalisasi ke `https://api.wasana.web.id/api/v1` | [app_config.dart](../mobile/lib/core/config/app_config.dart) |

---

## 2. Konfigurasi Production API & Keamanan Release

1. **Normalisasi Base URL ([app_config.dart](../mobile/lib/core/config/app_config.dart)):**
   - Flag `--dart-define=API_BASE_URL=https://api.wasana.web.id` maupun `https://api.wasana.web.id/api/v1` otomatis dinormalisasi ke **`https://api.wasana.web.id/api/v1`** tanpa duplikasi `/api/v1`.
   - Baik mode `APP_ENV=production` maupun build `--release` (`kReleaseMode`) menolak `API_BASE_URL` kosong maupun protokol non-HTTPS (`http://`) melalui `StateError`.
   - `SafeLoggingInterceptor` ([api_interceptors.dart](../mobile/lib/core/network/api_interceptors.dart)) otomatis nonaktif pada mode release & production sehingga tidak ada log request/token di `logcat`.
2. **Audit Permission Release ([AndroidManifest.xml](../mobile/android/app/src/main/AndroidManifest.xml)):**
   - Izin runtime pada APK release hanya `android.permission.INTERNET` (plus `com.wasana.wasana_mobile.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` bawaan AndroidX SDK 36) serta `<queries>` untuk `ACTION_VIEW` scheme `https` (deep link WhatsApp manual).
   - Tidak ada izin `CAMERA`, `READ_EXTERNAL_STORAGE`, `ACCESS_FINE_LOCATION`, maupun `usesCleartextTraffic="true"` pada APK release (`usesCleartextTraffic="true"` hanya aktif di manifest `src/debug/` dan `src/profile/`).
3. **Catatan Icon & Splash:**
   - Menggunakan `@mipmap/ic_launcher` dan `@style/LaunchTheme` bawaan yang segera beralih ke `SplashScreen` bertema gelap `#100E0B` ([splash_screen.dart](../mobile/lib/features/splash/presentation/splash_screen.dart)). Ganti file PNG `mipmap-*` pada iterasi branding apabila aset PNG logo resmi WASANA sudah diserahkan.

---

## 3. Pengaturan Release Signing & Keamanan Keystore

Konfigurasi Gradle pada [build.gradle.kts](../mobile/android/app/build.gradle.kts) membaca kredensial signing dari file lokal **`mobile/android/key.properties`** (atau fallback environment variable `WASANA_KEYSTORE_PATH`, `WASANA_KEYSTORE_PASSWORD`, `WASANA_KEY_ALIAS`, `WASANA_KEY_PASSWORD`) yang **diabaikan oleh Git** ([.gitignore](../.gitignore), [mobile/.gitignore](../mobile/.gitignore), `mobile/android/.gitignore`).

Jika build release (`assembleRelease` / `bundleRelease`) dijalankan tanpa konfigurasi signing yang valid, Gradle akan **menggagalkan build dengan `GradleException`** alih-alih menandatangani release dengan debug key.

### 3.1 Lokasi Keystore & Sertifikat Terverifikasi
- **Lokasi keystore aktif (di luar repo):** `C:\Users\USER\Documents\Alam\Kuliah\wasana-signing\wasana-upload-keystore.jks`
- **Lokasi backup privat (di luar repo):** `C:\Users\USER\Documents\Alam\Kuliah\wasana-private-backups\android-signing\` (`wasana-upload-keystore.jks` & `key.properties.backup`)
- **Format / Algoritma / Alias:** PKCS12 (`RSA 2048-bit`, validity `10.000` hari), alias `wasana_upload`
- **Certificate SHA-256 Digest:** `18:68:EA:75:D7:EF:02:1B:55:97:FB:E3:2B:35:A8:08:9A:6E:33:0B:A3:2A:28:10:DE:68:1F:2F:76:08:91:75`

> [!CAUTION]
> **Keamanan Keystore:** Jangan pernah memasukkan file `.jks`, `.keystore`, `key.properties`, maupun password keystore ke Git, chat, atau log CI/CD publik. Kehilangan signing keystore ini memaksa pengguna menghapus aplikasi lama sebelum dapat memasang pembaruan Direct APK. Simpan salinan terenkripsi di luar mesin build utama (mis. password manager / cloud privat terenkripsi).

### 3.2 Membuat Keystore Baru pada Mesin Lain (Contoh Template)
Pastikan `storePassword` dan `keyPassword` bernilai sama untuk format `PKCS12`:

```powershell
keytool -genkeypair -v -keystore C:\path\privat\wasana-upload-keystore.jks `
  -storetype PKCS12 -alias wasana_upload -keyalg RSA -keysize 2048 -validity 10000 `
  -dname "CN=WASANA Wedding Organizer, OU=Mobile, O=WASANA, L=Indonesia, C=ID"
```

Lalu buat file `mobile/android/key.properties` (jangan di-commit):

```properties
storePassword=<PASSWORD_KEYSTORE>
keyPassword=<PASSWORD_KEYSTORE>
keyAlias=wasana_upload
storeFile=C:/path/privat/wasana-upload-keystore.jks
```

---

## 4. Perintah Pengujian & Build Artifact

Jalankan seluruh perintah dari direktori `mobile/`:

### 4.1 Format, Analisis, & Unit/Widget Test
```bash
cd mobile
dart format lib test integration_test
flutter pub get
flutter analyze
flutter test
```

### 4.2 Build Debug APK (Internal QA / Dev Device)
```bash
cd mobile
flutter build apk --debug
```
- **Output:** `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`v1.0.1+2` terkompilasi bersih)

### 4.3 Build Signed Release APK (Distribusi Langsung `https://wasana.web.id/download/`)
```bash
cd mobile
flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.wasana.web.id
cd ..
powershell -ExecutionPolicy Bypass -File ".\scripts\prepare-direct-apk-release.ps1" -SyncWebsiteManifest
```
- **Output:** `mobile/build/app/outputs/flutter-apk/app-release.apk` (`59.072.356` bytes / ~`56.3 MB`, tersalin ke `%USERPROFILE%\Documents\WASANA-Releases\wasana-1.0.1-2.apk`, SHA-256 `08003d06baa9a7314f27ad56520b6ccc10a617ca592dda43ad0efdea594c52af`, sertifikat penandatangan terverifikasi `18:68:EA:...`).

### 4.4 Artefak Historis AAB (Opsional / Non-Distribusi)
Sesuai keputusan pemilik proyek pada **PHASE 16**, distribusi resmi Android WASANA hanya menggunakan **Direct APK** di `https://wasana.web.id/download/` (tidak memakai Google Play Store). Perintah `flutter build appbundle --release ...` dan artefak `.aab` (`PHASE 13`–`15`) hanya dipertahankan sebagai referensi historis build, lihat [direct-apk-distribution.md](direct-apk-distribution.md).

*(Catatan: Untuk memverifikasi tanda tangan APK secara lokal, jalankan `apksigner.bat verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk`.)*

---

## 5. Cara Memasang APK ke Perangkat Android

1. Aktifkan **USB Debugging** pada perangkat Android (untuk perangkat Xiaomi/MIUI/HyperOS aktifkan juga **Install via USB** di Developer Options dan pastikan layar dalam keadaan menyala/terbuka saat konfirmasi muncul).
2. Jika sebelumnya terpasang versi debug, hapus dahulu agar tidak bentrok tanda tangan (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`):
   ```powershell
   adb -s <DEVICE_ID> uninstall com.wasana.wasana_mobile
   ```
3. Pasang Release APK:
   ```powershell
   adb -s <DEVICE_ID> install -r mobile/build/app/outputs/flutter-apk/app-release.apk
   ```
   Atau salin `app-release.apk` ke penyimpanan internal HP lalu instal secara manual melalui File Manager.

---

## 6. Troubleshooting Umum

| Masalah | Penyebab | Solusi |
|---|---|---|
| `KeytoolException: Failed to read key ... Given final block not properly padded` | `storetype PKCS12` memakai `storePassword` dan `keyPassword` berbeda, atau backslash tidak ter-escape di `key.properties` | Gunakan password alfanumerik yang sama untuk `storePassword` & `keyPassword` serta pakai forward slash `/` pada `storeFile` |
| `INSTALL_FAILED_USER_RESTRICTED: Install canceled by user` | Layar HP terkunci atau konfirmasi MIUI/HyperOS **Install via USB** belum disetujui pada perangkat | Buka kunci layar HP, aktifkan **Install via USB** di Developer Options, dan ketuk **Install** saat prompt muncul (atau instal manual APK) |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | APK sebelumnya memakai debug key, sedangkan APK baru memakai release key | Jalankan `adb uninstall com.wasana.wasana_mobile` lalu instal ulang `app-release.apk` |
| Endpoint API mengembalikan `404` / duplikasi `/api/v1` | `API_BASE_URL` tidak tepat atau versi kode lama | Pastikan `AppConfig.resolveBaseUrl()` terbaru terpakai (`https://api.wasana.web.id` atau `https://api.wasana.web.id/api/v1` keduanya aman) |
| `GradleException: Android release signing belum dikonfigurasi` | `mobile/android/key.properties` atau env `WASANA_KEYSTORE_*` belum ada saat build `--release` | Siapkan `mobile/android/key.properties` atau set seluruh environment variable signing |
