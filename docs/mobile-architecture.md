# Mobile Architecture — WASANA Mobile (Flutter)

Dokumen ini menjelaskan arsitektur kode **WASANA Mobile** berbasis Flutter (`3.50.4`) dan Dart (`3.14.4`) menggunakan pendekatan **feature-first architecture**.

---

## 1. Prinsip Arsitektur

- **Feature-First Modularization:** Fitur dipecah berdasarkan domain dan peran pengguna (`splash`, `welcome`, `auth`, `customer/*`, `admin/*`), sedangkan infrastruktur lintas fitur ditempatkan pada `core/` dan `shared/`.
- **Centralized Design Tokens & Dual-Role Theme:** Seluruh warna, tipografi, jarak, dan radius diambil dari `core/theme/` agar tampilan Customer (light ivory) dan Admin (executive dark) seragam dan mudah dipelihara.
- **Single Network Entry Point:** Seluruh komunikasi HTTP menuju Laravel `/api/v1` melalui `ApiClient` berbasis `Dio`, dilengkapi `AuthTokenInterceptor`, `SafeLoggingInterceptor`, dan `ApiErrorMapper`.
- **Secure Token Persistence:** Token Sanctum dan metadata sesi disimpan melalui `SecureStorageService` (`FlutterSecureStorage`), bukan `SharedPreferences` biasa.
- **Server-Authoritative Roles:** Role `customer` / `admin` pada perangkat hanya digunakan untuk pengalaman navigasi; seluruh hak akses data tetap divalidasi oleh backend Laravel.

---

## 2. Struktur Folder (`mobile/`)

```text
mobile/
├── assets/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart                  # Root MaterialApp.router + tema adaptif role
│   │   ├── app_providers.dart        # Provider pusat Riverpod (API base URL, ApiClient, splash delay)
│   │   └── app_router.dart           # Konfigurasi GoRouter + RouterRefreshNotifier
│   ├── core/
│   │   ├── config/
│   │   │   ├── app_config.dart       # Resolver APP_ENV & --dart-define=API_BASE_URL
│   │   │   ├── app_constants.dart    # Nama brand, tagline, WhatsApp, timezone Asia/Jakarta
│   │   │   └── asset_config.dart     # Konfigurasi path asset logo/foto terpusat
│   │   ├── errors/
│   │   │   └── api_error_mapper.dart # Pemetaan DioException & HTTP status ke ApiException aman
│   │   ├── network/
│   │   │   ├── api_client.dart       # Wrapper Dio GET/POST/PUT/PATCH/DELETE + timeout
│   │   │   ├── api_exceptions.dart   # Tipe exception terstruktur untuk UI
│   │   │   ├── api_interceptors.dart # Bearer token injector, 401 handler, & dev safe logging
│   │   │   └── api_response.dart     # Parser envelope Laravel {success, message, data, meta}
│   │   ├── routing/
│   │   │   ├── app_routes.dart       # Konstanta path & AppRoutes.evaluateRedirect guard
│   │   │   └── route_names.dart      # Nama rute GoRouter
│   │   ├── storage/
│   │   │   └── secure_storage_service.dart # Abstraksi FlutterSecureStorage (token & user)
│   │   ├── theme/
│   │   │   ├── admin_theme.dart
│   │   │   ├── app_colors.dart
│   │   │   ├── app_radii.dart
│   │   │   ├── app_spacing.dart
│   │   │   ├── app_theme.dart
│   │   │   ├── app_typography.dart
│   │   │   └── customer_theme.dart
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart # Format Rupiah: Rp1.500.000
│   │   │   ├── date_formatter.dart     # Tanggal kalender non-shifting & WIB (Asia/Jakarta)
│   │   │   └── validators.dart         # Validasi form & normalisasi WhatsApp (628...)
│   │   └── widgets/
│   │       ├── app_card.dart
│   │       ├── app_divider.dart
│   │       ├── app_text_field.dart
│   │       ├── confirmation_dialog.dart
│   │       ├── empty_state.dart
│   │       ├── error_state.dart
│   │       ├── loading_widget.dart
│   │       ├── outline_button.dart
│   │       ├── package_card.dart
│   │       ├── password_field.dart
│   │       ├── primary_button.dart
│   │       ├── profile_avatar.dart
│   │       ├── secondary_button.dart
│   │       ├── section_header.dart
│   │       ├── status_badge.dart
│   │       ├── wasana_widgets.dart     # Barrel export widgets inti
│   │       └── wasana_wordmark.dart    # Placeholder wordmark / asset switcher
│   ├── features/
│   │   ├── splash/presentation/splash_screen.dart
│   │   ├── welcome/presentation/welcome_screen.dart
│   │   ├── auth/presentation/auth_session_provider.dart
│   │   ├── customer/
│   │   │   ├── shell/customer_shell.dart
│   │   │   ├── home/                  # Beranda & konten publik (settings/packages/gallery)
│   │   │   ├── packages/              # Daftar paket, detail paket, & kontak WASANA
│   │   │   ├── gallery/               # Grid galeri filter kategori, pagination, & lightbox
│   │   │   ├── bookings/              # Form booking, summary, sukses, daftar & detail timeline
│   │   │   └── profile/               # Profil, edit profil, & ubah password (dipakai Customer/Admin)
│   │   └── admin/
│   │       ├── shell/admin_shell.dart
│   │       ├── dashboard/             # Dashboard 11 KPI, recent bookings, & upcoming events
│   │       ├── bookings/              # Daftar, cari, filter, detail snapshot, & dialog ubah status
│   │       ├── packages/              # Daftar, detail, form tambah/edit, reorder fasilitas, & upload foto
│   │       ├── clients/               # Daftar & detail klien read-only beserta riwayat booking
│   │       └── profile/               # Profil admin, akses edit/ubah password, & logout
│   └── shared/
│       ├── models/                    # DTO selaras kontrak JSON /api/v1
│       └── widgets/
│           └── placeholder_page.dart  # Template halaman utilitas
└── test/
    ├── widget_test.dart
    ├── core/
    │   ├── config/app_config_and_network_test.dart
    │   ├── routing/app_routes_guard_test.dart
    │   ├── utils/formatters_test.dart
    │   └── widgets/design_system_widgets_test.dart
    └── features/
        ├── auth/auth_repository_and_screens_test.dart
        ├── customer/
        │   ├── booking_flow_and_history_test.dart
        │   └── home_packages_gallery_test.dart
        └── admin/
            ├── admin_bookings_test.dart
            ├── admin_clients_and_profile_test.dart
            ├── admin_dashboard_and_auth_test.dart
            └── admin_packages_test.dart
```

---

## 3. Konfigurasi API & Keamanan Jaringan

- Base URL dibaca melalui `--dart-define=API_BASE_URL=...` dan `--dart-define=APP_ENV=development|production` di [app_config.dart](../mobile/lib/core/config/app_config.dart).
- Default (termasuk saat `flutter run` tanpa `--dart-define`) mengarah langsung ke **`https://api.wasana.web.id/api/v1`** dan tetap menormalisasi agar prefix `/api/v1` hanya ditambahkan satu kali.
- Developer tetap dapat melakukan override ke backend lokal via `--dart-define=API_BASE_URL=http://10.0.2.2:8000` (Android Emulator) atau `http://127.0.0.1:8000` (iOS Simulator / Desktop / Web).
- Pada mode `production` (`APP_ENV=production`) dan `--release`, protokol selain `https://` tetap ditolak dengan `StateError`.
- Logging HTTP melalui `SafeLoggingInterceptor` hanya aktif ketika `!kReleaseMode && !AppConfig.isProduction` dan hanya mencetak method, path, serta status code (tidak pernah mencetak `Authorization` header, password, maupun token).
- Pada respons `401` (di luar `/login` dan `/register`), `AuthTokenInterceptor` otomatis memanggil `onUnauthorized` untuk menghapus sesi dari `SecureStorageService`.
- Request `POST` tidak memiliki mekanisme retry otomatis agar tidak berisiko mengirim pengajuan booking ganda.
