import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';

/// Konfigurasi environment aplikasi WASANA Mobile.
enum AppEnvironment { development, production }

/// Konfigurasi runtime yang dapat di-override melalui `--dart-define`.
class AppConfig {
  const AppConfig._();

  static const String defaultApiBaseUrl = 'https://api.wasana.web.id';

  static const String envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String _definedApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultApiBaseUrl,
  );

  static const String _definedUpdateManifestUrl = String.fromEnvironment(
    'UPDATE_MANIFEST_URL',
    defaultValue: '',
  );

  /// Timeout jaringan default aplikasi.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
  static const Duration updateCheckTimeout = Duration(seconds: 8);

  static AppEnvironment get environment => parseEnvironment(envName);

  static bool get isProduction => environment == AppEnvironment.production;

  /// Mengonversi nama environment ke [AppEnvironment].
  static AppEnvironment parseEnvironment(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'production' || normalized == 'prod') {
      return AppEnvironment.production;
    }
    return AppEnvironment.development;
  }

  /// Base URL REST API (`/api/v1`).
  ///
  /// - Default (termasuk saat `flutter run` tanpa `--dart-define`):
  ///   `https://api.wasana.web.id/api/v1`
  /// - Dapat di-override melalui `--dart-define=API_BASE_URL=...` untuk
  ///   development lokal atau testing (mis. `http://10.0.2.2:8000`)
  /// - Mendukung host root maupun path `/api/v1` tanpa duplikasi prefix
  static String get apiBaseUrl => resolveBaseUrl(
    env: environment,
    definedApiBaseUrl: _definedApiBaseUrl,
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
    isRelease: kReleaseMode,
  );

  /// Resolver murni agar konfigurasi base URL mudah diuji secara unit test.
  static String resolveBaseUrl({
    required AppEnvironment env,
    required String definedApiBaseUrl,
    required TargetPlatform platform,
    required bool isWeb,
    bool isRelease = false,
  }) {
    final trimmed = definedApiBaseUrl.trim();
    final rawUrl = trimmed.isEmpty ? defaultApiBaseUrl : trimmed;
    var normalized = rawUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);

    if (env == AppEnvironment.production || isRelease) {
      if (uri == null ||
          uri.scheme.toLowerCase() != 'https' ||
          uri.host.isEmpty) {
        throw StateError(
          'API_BASE_URL pada mode release/production wajib menggunakan HTTPS.',
        );
      }
    }

    final cleanPath = (uri?.path ?? '').replaceFirst(RegExp(r'/+$'), '');
    if (!cleanPath.endsWith('/api/v1')) {
      normalized = '$normalized/api/v1';
    }

    return normalized;
  }

  /// URL manifest `version.json` untuk pemeriksaan pembaruan Direct APK.
  ///
  /// Dapat di-override via `--dart-define=UPDATE_MANIFEST_URL=...` saat pengujian.
  static String get updateManifestUrl => resolveUpdateManifestUrl(
    env: environment,
    definedManifestUrl: _definedUpdateManifestUrl,
    isRelease: kReleaseMode,
  );

  /// Resolver murni untuk URL manifest update agar aman dan mudah diuji.
  static String resolveUpdateManifestUrl({
    required AppEnvironment env,
    required String definedManifestUrl,
    bool isRelease = false,
  }) {
    final trimmed = definedManifestUrl.trim();
    if (trimmed.isEmpty) {
      return AppConstants.defaultUpdateManifestUrl;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) {
      throw StateError('UPDATE_MANIFEST_URL tidak valid.');
    }

    if (env == AppEnvironment.production || isRelease) {
      if (uri.scheme.toLowerCase() != 'https' ||
          !isOfficialUpdateHost(uri.host)) {
        throw StateError(
          'UPDATE_MANIFEST_URL pada mode release/production wajib HTTPS pada domain resmi wasana.web.id.',
        );
      }
    }

    return trimmed;
  }

  /// Memvalidasi apakah host URL pembaruan termasuk domain resmi WASANA.
  static bool isOfficialUpdateHost(String host) {
    final normalized = host.trim().toLowerCase();
    return normalized == AppConstants.officialWebsiteHost;
  }

  /// Memvalidasi apakah URL APK / halaman unduh berasal dari sumber HTTPS resmi WASANA.
  static bool isTrustedOfficialUpdateUri(
    Uri? uri, {
    bool requireApkExt = false,
  }) {
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        !isOfficialUpdateHost(uri.host)) {
      return false;
    }
    if (requireApkExt && !uri.path.toLowerCase().endsWith('.apk')) {
      return false;
    }
    return true;
  }
}
