# Roadmap Distribusi Aplikasi Mobile — WASANA Wedding Organizer

> **Status Dokumen:** Aktif (Diperbarui pada PHASE 16 — Keputusan Distribusi Resmi Pemilik Proyek).
> **Keputusan Strategis:** Aplikasi Android WASANA didistribusikan secara **langsung (Direct APK Only)** melalui situs web resmi **`https://wasana.web.id/download/`** — **tidak melalui Google Play Store, Google Play Console, maupun Play App Signing**.

---

## 1. Jalur Distribusi Resmi (Direct APK)

### Android (Prioritas Utama — Aktif)

| Komponen | Keputusan Final |
|---|---|
| Format Distribusi Pengguna | File **`.apk`** bertanda tangan resmi (`wasana-<version_name>-<version_code>.apk`) |
| Kanal Resmi Unduh | **`https://wasana.web.id/download/`** |
| Manifest Versi Otomatis | **`https://wasana.web.id/download/version.json`** |
| Nama Paket (`applicationId`) | `com.wasana.wasana_mobile` |
| Sertifikat Signing | Release Keystore WASANA (`CN=WASANA Wedding Organizer`, SHA-256 `18:68:EA:75:D7:EF:02:1B:55:97:FB:E3:2B:35:A8:08:9A:6E:33:0B:A3:2A:28:10:DE:68:1F:2F:76:08:91:75`) |
| Mekanisme Instalasi | Browser Android + persetujuan eksplisit pengguna melalui **Android Package Installer** (tanpa silent install) |
| Artefak Historis AAB | `.aab` dari PHASE 13 hanya disimpan sebagai arsip lokal build historis, **bukan** artefak distribusi pengguna |

**Aturan Wajib Pemeliharaan:**
1. Jangan mengubah `applicationId` (`com.wasana.wasana_mobile`) atau mengganti keystore release agar pembaruan versi tidak memaksa pengguna menghapus aplikasi lama.
2. Selalu naikkan `versionCode` secara monoton (`1 -> 2 -> 3 ...`) dan perbarui `versionName` pada `mobile/pubspec.yaml`.
3. Validasi setiap build rilis dengan `scripts/prepare-direct-apk-release.ps1` sebelum diunggah ke hosting.
4. Unggah file `.apk` terlebih dahulu ke `/public_html/wasana.web.id/download/releases/` sebelum memperbarui `version.json`.

---

## 2. Alur Pembaruan di Dalam Aplikasi

1. Setelah splash screen selesai, aplikasi membaca `version.json` secara non-blocking melalui instance HTTP terpisah (tanpa mengirim token Sanctum).
2. Jika `version_code` pada manifest resmi lebih besar dari `versionCode` terpasang dan seluruh validasi (HTTPS, domain `wasana.web.id`, `package_name`, SHA-256, ukuran, release notes) terpenuhi:
   - Aplikasi menampilkan notifikasi pembaruan satu kali per sesi serta banner halus di Beranda/Dashboard dan menu Profil.
   - Pengguna dapat menekan **Unduh Pembaruan** yang membuka tautan HTTPS resmi di browser Android.
   - Pengguna juga dapat memeriksa pembaruan secara manual kapan saja melalui menu **Profil -> Periksa Pembaruan**.
3. Pemasangan akhir selalu dilakukan melalui **Android Package Installer** dengan persetujuan pengguna.

---

## 3. Distribusi iOS (Tertunda / Blocked pada PHASE 14)

- Status iOS tetap `Partially Completed` dan membutuhkan macOS + Xcode yang kompatibel, Apple Developer Program berbayar, provisioning profile, dan pengujian iPhone fisik.
- Hingga prasyarat Apple terpenuhi, seluruh distribusi pengguna difokuskan pada Android Direct APK melalui `https://wasana.web.id/download/`.

---

## 4. Checklist Tiap Rilis Versi Baru

1. Uji seluruh kode dan `flutter analyze` serta `flutter test` lulus.
2. Naikkan versi pada `mobile/pubspec.yaml` (`versionName+versionCode`).
3. Bangun Release APK bertanda tangan resmi pointing ke `https://api.wasana.web.id`.
4. Jalankan `scripts/prepare-direct-apk-release.ps1 -SyncWebsiteManifest`.
5. Uji pemasangan upgrade langsung (`adb install -r`) pada versi aplikasi yang sudah terpasang tanpa menghapus data pengguna.
6. Unggah file APK dan `version.json` ke server `wasana.web.id` melalui cPanel, lalu verifikasi live URL `https://wasana.web.id/download/` dan `version.json`.
