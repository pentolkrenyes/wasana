import 'package:flutter/foundation.dart';

/// Konfigurasi environment aplikasi WASANA Mobile.
enum AppEnvironment { development, production }

/// Konfigurasi runtime yang dapat di-override melalui `--dart-define`.
class AppConfig {
  const AppConfig._();

  static const String envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String _definedApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Timeout jaringan default aplikasi.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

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
  /// - Android Emulator: `http://10.0.2.2:8000/api/v1`
  /// - iOS Simulator / desktop / web: `http://127.0.0.1:8000/api/v1`
  /// - Perangkat fisik / production: wajib `--dart-define=API_BASE_URL=...`
  ///   (mendukung host root `https://api.wasana.web.id` maupun `/api/v1` tanpa duplikasi)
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
    if (trimmed.isNotEmpty) {
      var normalized = trimmed.replaceFirst(RegExp(r'/+$'), '');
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

    if (env == AppEnvironment.production || isRelease) {
      throw StateError(
        'API_BASE_URL wajib dikonfigurasi melalui --dart-define pada mode release/production.',
      );
    }

    if (!isWeb && platform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }
}
