# Direktori Rilis APK WASANA (`releases/`)

Folder ini merupakan target direktori `https://wasana.web.id/download/releases/` di server hosting.

**PENTING UNTUK GIT REPOSITORY:**
- **JANGAN PERNAH meng-commit file `.apk` atau `.aab` ke repository Git.**
- File biner APK rilis disiapkan di luar repository melalui skrip:
  `scripts/prepare-direct-apk-release.ps1`
  yang menyimpan artefak siap unggah ke `%USERPROFILE%\Documents\WASANA-Releases\`.
- Saat memublikasikan rilis baru ke `https://wasana.web.id/download/`:
  1. Unggah `wasana-<version_name>-<version_code>.apk` ke folder `/public_html/wasana.web.id/download/releases/`.
  2. Unggah `version.json` hasil skrip ke `/public_html/wasana.web.id/download/version.json` setelah file APK selesai terunggah penuh.
  3. Verifikasi ukuran dan checksum SHA-256 sesuai `version.json`.
