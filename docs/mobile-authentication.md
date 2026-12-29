# Mobile Authentication & Session Management — WASANA Mobile

Dokumen ini menjelaskan implementasi autentikasi Laravel Sanctum dan manajemen sesi di aplikasi Flutter **WASANA Mobile**.

---

## 1. Alur Login (`LoginScreen` -> `AuthRepository.login`)

1. Pengguna memasukkan `identifier` (nomor WhatsApp format bebas atau email) dan `password` pada [login_screen.dart](../mobile/lib/features/auth/presentation/login_screen.dart).
2. `AuthRepository` menormalkan nomor telepon ke format `628...` (atau huruf kecil bila email) lalu mengirim `POST /api/v1/login`.
3. Setelah menerima `token` dan `user`:
   - Access token disimpan terenkripsi menggunakan `SecureStorageService` (`FlutterSecureStorage`, KeyStore AES-GCM di Android / Keychain di iOS).
   - Aplikasi memverifikasi profil aktual melalui `GET /api/v1/profile` untuk memastikan role terbaru dari server.
4. `AuthSessionNotifier` memperbarui `authSessionProvider`:
   - `role == customer` -> diarahkan ke `/home` (`CustomerShell`).
   - `role == admin` -> diarahkan ke `/admin/dashboard` (`AdminShell`) sesuai `AppRoutes.evaluateRedirect`.
5. Apabila API mengembalikan `401 Unauthorized` atau error validasi `422`, pesan ramah pengguna ditampilkan tanpa mengekspos detail SQL atau stack trace.

---

## 2. Alur Registrasi (`RegisterScreen` -> `AuthRepository.register`)

1. Formulir pada [register_screen.dart](../mobile/lib/features/auth/presentation/register_screen.dart) memvalidasi nama, nomor WhatsApp (`Validators.phoneNumber`), email opsional (`Validators.email`), password minimal 8 karakter dengan huruf & angka (`Validators.password`), dan konfirmasi password.
2. Sebelum dikirim ke `POST /api/v1/register`, nomor WhatsApp dinormalisasi menggunakan `Validators.normalizePhone()` (`628...`), dan role tidak pernah dikirim oleh client (ditetapkan server sebagai `customer`).
3. Karena endpoint `/register` backend mengembalikan `token` Sanctum dan objek `user`, sesi langsung disimpan ke `SecureStorageService` dan pengguna diarahkan ke `/home`. Bila respons tidak menyertakan token, alur otomatis mengarahkan pengguna ke `/login`.

---

## 3. Session Restoration, 401 Cleanup, & Logout

### Restore Session saat Startup (`SplashScreen`)
1. `SplashScreen` memanggil `authSessionProvider.notifier.restoreSession()`.
2. `AuthSessionNotifier` memeriksa keberadaan token pada `SecureStorageService`.
3. Jika token tersedia, aplikasi memverifikasi keabsahannya ke `GET /api/v1/profile`:
   - Berhasil (`200`): user diperbarui dan status menjadi `AuthStatus.authenticated`.
   - Gagal `401`/`403`: token & data sesi lokal dihapus, status menjadi `AuthStatus.unauthenticated`.
   - Offline/timeout: sesi lokal dipulihkan sementara dari cache terenkripsi bila profil sebelumnya tersimpan, agar pengalaman tetap stabil saat sinyal terputus.

### Auto Cleanup saat HTTP `401`
- `AuthTokenInterceptor` menyematkan header `Authorization: Bearer <token>` pada setiap request kecuali saat gagal kredensial pada `/login` atau `/register`.
- Setiap respons `401` pada endpoint terproteksi otomatis memicu `authSessionProvider.notifier.clearSession()`, menghapus token lokal dan mengarahkan pengguna ke halaman login.

### Logout & Profile Management
- Pengguna dapat melihat profil (`GET /api/v1/profile`), mengedit nama/WhatsApp/email (`PUT /api/v1/profile`), serta mengganti password (`POST /api/v1/change-password`).
- Tekan **Keluar Akun** memunculkan dialog konfirmasi; jika dikonfirmasi, aplikasi memanggil `POST /api/v1/logout` untuk mencabut token di server, menghapus seluruh isi `SecureStorageService`, dan mengarahkan ke `/welcome`.
