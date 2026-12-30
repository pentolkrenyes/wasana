# Panduan Branding Resmi, App Icon, & Animated Splash Screen — WASANA Mobile

Dokumen ini mencatat spesifikasi aset branding resmi **WASANA**, konfigurasi App Icon dan Native Splash Screen untuk Android dan iOS, implementasi Animated Splash Screen Flutter, integrasi startup sesi, serta hasil verifikasi **PHASE 14.5**.

---

## 1. Logo Sumber Resmi & Aturan Penggunaan

- **File master resmi:** [wasana_icon_rounded.webp](../mobile/assets/branding/wasana_icon_rounded.webp) (`1024 × 1024 px`, format WebP lossless, color mode RGBA) berasal langsung dari aset resmi pemilik proyek.
- **Ekstraksi foreground transparan (untuk background `#F9F4EA` & safe-zone adaptive/splash):** [wasana_logo_foreground.png](../mobile/assets/branding/wasana_logo_foreground.png) diekstrak secara anti-aliased dari master resmi tanpa mengubah bentuk monogram `W`, bintang gold, lengkungan gold, maupun tipografi tulisan `WASANA`.
- **Aturan baku branding:**
  - Gunakan aset master resmi sebagai satu-satunya sumber ikon dan logo aplikasi.
  - Dilarang mengganti bentuk huruf `W`, posisi bintang gold, lengkungan gold, maupun proporsi tulisan `WASANA`.
  - Dilarang menambahkan tulisan *"Wedding Organizer"* pada komposisi ikon maupun splash screen.

---

## 2. Palet Warna Resmi Branding

Ditambahkan ke [app_colors.dart](../mobile/lib/core/theme/app_colors.dart) selaras dengan warna logo resmi (tanpa mengubah token tema fungsional Customer `#F4EFE5` dan Admin `#100E0B`):

| Peran | Token Dart | Kode Hex | Penggunaan |
|---|---|---|---|
| Background Splash & Icon | `WasanaColors.brandCream` | `#F9F4EA` | Latar native splash, Android adaptive icon, iOS full-bleed AppIcon, & Animated SplashScreen |
| Dark Brown Monogram | `WasanaColors.brandDarkBrown` | `#4B2E1E` | Monogram `W`, teks `WASANA`, & dot loading 1 & 3 |
| Gold Accent | `WasanaColors.brandGold` | `#C9A45C` | Bintang gold, lengkungan gold, & dot loading tengah (dot 2) |

---

## 3. Pengolahan App Icon Android

Seluruh density (`mdpi`, `hdpi`, `xhdpi`, `xxhdpi`, `xxxhdpi`) dihasilkan dari master resmi melalui `mobile/android/app/src/main/res/`:

1. **Legacy Launcher Icon (`mipmap-*/ic_launcher.png`):**
   - Ukuran: `48×48` (`mdpi`), `72×72` (`hdpi`), `96×96` (`xhdpi`), `144×144` (`xxhdpi`), `192×192` (`xxxhdpi`) menggunakan bentuk rounded-square resmi penuh.
2. **Adaptive Icon (`mipmap-anydpi-v26/ic_launcher.xml`):**
   - **Background:** `@color/ic_launcher_background` (`#F9F4EA`) pada [values/colors.xml](../mobile/android/app/src/main/res/values/colors.xml) dan [values-night/colors.xml](../mobile/android/app/src/main/res/values-night/colors.xml).
   - **Foreground:** `mipmap-*/ic_launcher_foreground.png` (`108×108`, `162×162`, `216×216`, `324×324`, `432×432 px`). Artwork ditempatkan pada skala `0.42` agar diagonal bounding box berada di dalam lingkaran safe-zone `66/108 dp` sehingga huruf `W`, bintang gold, dan tulisan `WASANA` tidak pernah terpotong oleh mask lingkaran/squircle OEM.

---

## 4. Pengolahan App Icon iOS

Seluruh 15 berkas PNG pada [AppIcon.appiconset](../mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json) (`20×20` sampai `1024×1024`) dihasilkan ulang dari aset resmi WASANA dengan ketentuan Apple App Store Connect:

- **Master App Store (`Icon-App-1024x1024@1x.png`):** `1024 × 1024 px`, color mode **`RGB` opaque (tanpa saluran alpha/transparansi)**.
- **Background penuh `#F9F4EA`:** Tidak menggambar sudut membulat (*rounded corner*) manual karena sistem iOS menerapkan maskingnya sendiri secara otomatis, sementara skala dan komposisi logo dipertahankan proporsional di tengah kanvas.

---

## 5. Native Splash Screen

### Android (`LaunchTheme` + Android 12+ SplashScreen API)
- **Pre-API 31:** [drawable/launch_background.xml](../mobile/android/app/src/main/res/drawable/launch_background.xml) dan [drawable-v21/launch_background.xml](../mobile/android/app/src/main/res/drawable-v21/launch_background.xml) menampilkan `@color/splash_background` (`#F9F4EA`) dengan `drawable-*/splash_logo.png` rata tengah, serta [values/styles.xml](../mobile/android/app/src/main/res/values/styles.xml) / [values-night/styles.xml](../mobile/android/app/src/main/res/values-night/styles.xml) mengarahkan `NormalTheme` ke latar `#F9F4EA` agar transisi ke Flutter bebas kedip gelap/putih.
- **API 31+ (Android 12–16):** [values-v31/styles.xml](../mobile/android/app/src/main/res/values-v31/styles.xml) dan [values-night-v31/styles.xml](../mobile/android/app/src/main/res/values-night-v31/styles.xml) mengonfigurasi `android:windowSplashScreenBackground` (`#F9F4EA`), `android:windowSplashScreenAnimatedIcon` (`@drawable/splash_icon_v31`), dan `android:windowSplashScreenIconBackgroundColor` (`#F9F4EA`) menggunakan `drawable-*/splash_icon_v31.png` (skala aman `0.40` di dalam lingkaran tengah Android 12+ agar tidak terpotong).

### iOS (`LaunchScreen.storyboard` & `Main.storyboard`)
- [LaunchScreen.storyboard](../mobile/ios/Runner/Base.lproj/LaunchScreen.storyboard) menggunakan warna latar `#F9F4EA` (`sRGB 0.976, 0.957, 0.918`) dan `UIImageView` (`220×220 pt`, `scaleAspectFit`) merujuk `LaunchImage` (`220/440/660 px` pada [LaunchImage.imageset](../mobile/ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json)).
- [Main.storyboard](../mobile/ios/Runner/Base.lproj/Main.storyboard) juga disetel ke `#F9F4EA` untuk transisi halus sebelum frame Flutter pertama tampil.

---

## 6. Animated Splash Screen Flutter

Diimplementasikan di [splash_screen.dart](../mobile/lib/features/splash/presentation/splash_screen.dart) dengan animasi Flutter bawaan (tanpa package tambahan):

- **Tampilan:** Latar `#F9F4EA` (`WasanaColors.brandCream`), aset foreground resmi (`AssetConfig.foregroundLogoAssetPath`) `220×220` di tengah layar, tanpa tulisan *"Wedding Organizer"*.
- **Animasi Logo:** `AnimationController` (`520ms`, `Curves.easeOutCubic`) menggerakkan `FadeTransition` (`0.0 → 1.0`) dan `ScaleTransition` (`0.88 → 1.0`).
- **Indikator Loading Tiga Titik (`_BrandThreeDotLoader`):** `AnimationController` (`1050ms`, `.repeat()`) + `AnimatedBuilder` menggerakkan 3 titik lingkaran (`9×9 dp`) berwarna `#4B2E1E`, `#C9A45C`, dan `#4B2E1E` secara bergelombang (skala, opasitas, dan translasi vertikal halus).

---

## 7. Integrasi Startup & Konsistensi Branding Dalam Aplikasi

- **Alur Startup ([splash_screen.dart](../mobile/lib/features/splash/presentation/splash_screen.dart) & [auth_session_provider.dart](../mobile/lib/features/auth/presentation/auth_session_provider.dart)):**
  1. `SplashScreen` memicu `restoreSession()` yang membaca token dari Secure Storage dan memvalidasi ke `/api/v1/profile` (dengan fallback cache aman bila offline sementara, atau cleanup otomatis pada HTTP `401`/`403`).
  2. Menunggu `splashDurationProvider` (`550ms` default; `Duration.zero` pada unit test) tanpa delay buatan berlebihan atau loop request berulang.
  3. Penanganan error berlapis memastikan status tidak pernah terjebak di `AuthStatus.initializing` (anti infinite loading): jika terjadi error startup, sesi dibersihkan dan diarahkan aman ke `/welcome`.
  4. Role routing: guest → `/welcome`, customer → `/home`, admin → `/admin/dashboard`.
- **Konsistensi Dalam Layar Aplikasi:**
  - [asset_config.dart](../mobile/lib/core/config/asset_config.dart) & [pubspec.yaml](../mobile/pubspec.yaml) mendaftarkan `assets/branding/`.
  - [wasana_wordmark.dart](../mobile/lib/core/widgets/wasana_wordmark.dart) menampilkan aset resmi `wasana_icon_rounded.webp` pada layar `Welcome` & `Login` (menggantikan kotak placeholder huruf `W`), serta ikon resmi juga tampil pada AppBar [home_screen.dart](../mobile/lib/features/customer/home/presentation/home_screen.dart), AppBar [admin_dashboard_screen.dart](../mobile/lib/features/admin/dashboard/presentation/admin_dashboard_screen.dart), serta tablet `NavigationRail` pada [customer_shell.dart](../mobile/lib/features/customer/shell/customer_shell.dart) dan [admin_shell.dart](../mobile/lib/features/admin/shell/admin_shell.dart).

---

## 8. Lokasi Aset & Cara Mengganti Logo di Masa Depan

- **Lokasi aset utama:**
  - `mobile/assets/branding/wasana_icon_rounded.webp` (master `1024×1024` RGBA WebP)
  - `mobile/assets/branding/wasana_logo_foreground.png` (foreground transparan untuk splash & background `#F9F4EA`)
  - Dikonfigurasi terpusat di [asset_config.dart](../mobile/lib/core/config/asset_config.dart).
- **Cara mengganti logo:** Ganti kedua file di `mobile/assets/branding/`, lalu perbarui `mipmap-*/ic_launcher*.png`, `drawable-*/splash*.png`, `ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png` (wajib `RGB` opaque tanpa alpha), dan `LaunchImage.imageset/*.png` mengikuti margin safe-zone yang sama, tanpa perlu mengubah file UI per halaman.

---

## 9. Hasil Pengujian & Build (PHASE 14.5)

| Pemeriksaan | Hasil | Detail |
|---|---|---|
| `dart format lib test integration_test` | **Lulus** | `124 files` terformat bersih (exit code `0`) |
| `flutter analyze --no-pub` | **Lulus** | `No issues found!` (exit code `0`) |
| `flutter test --no-pub` | **Lulus** | **67/67 PASS** (`+4` test baru di [splash_screen_test.dart](../mobile/test/features/splash/splash_screen_test.dart) mencakup `#F9F4EA`, logo resmi, 3 dots `#4B2E1E`/`#C9A45C`, animasi fade/scale, pemulihan sesi Customer & Admin, fallback anti infinite loading, serta regression test back navigation Android 16 tetap hijau) |
| Debug APK (`https://api.wasana.web.id`) | **Lulus** | `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`208.339.442` bytes, `221.4s`, exit code `0`) |
| Signed Release APK (`https://api.wasana.web.id`) | **Lulus** | `mobile/build/app/outputs/flutter-apk/app-release.apk` (`58.793.372` bytes / `56.1 MB`, `apksigner` SHA-256 `18:68:...` valid) |
| Signed Release AAB (`https://api.wasana.web.id`) | **Lulus** | `mobile/build/app/outputs/bundle/release/app-release.aab` (`57.340.134` bytes / `54.7 MB`, `jarsigner -verify` valid beserta aset `assets/branding/`) |
| Instalasi & Peluncuran di Perangkat Fisik | **Lulus** | `adb install -r` pada Xiaomi `2312FPCA6G` (`qsvobutg4xwomjrk`) → `Success`, `.MainActivity` aktif berjalan di layar (`PID 23734`) |
| Build iOS Simulator / Archive / IPA | **Blocked** | Tetap berstatus `Blocked` (host Windows 11; membutuhkan macOS Sequoia 15.6+ & Xcode 26+) |
