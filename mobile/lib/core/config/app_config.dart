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

  static AppEnvironment get environment {
    if (envName.toLowerCase() == 'production' ||
        envName.toLowerCase() == 'prod') {
      return AppEnvironment.production;
    }
    return AppEnvironment.development;
  }

  static bool get isProduction => environment == AppEnvironment.production;

  /// Base URL REST API (`/api/v1`).
  ///
  /// Untuk development lokal:
  /// - Android Emulator mengarah ke `10.0.2.2:8000`
  /// - iOS Simulator / desktop mengarah ke `127.0.0.1:8000`
  /// - Perangkat fisik atau production wajib mengisi `--dart-define=API_BASE_URL=...`
  static String get apiBaseUrl {
    if (_definedApiBaseUrl.isNotEmpty) {
      return _definedApiBaseUrl;
    }
    if (isProduction) {
      throw StateError(
        'API_BASE_URL wajib dikonfigurasi melalui --dart-define pada mode production.',
      );
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }
}
