import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../domain/app_update_info.dart';

/// Data source HTTP khusus untuk memeriksa manifest pembaruan Direct APK.
///
/// Menggunakan instance [Dio] terpisah agar token Sanctum tidak pernah dikirim
/// ke server static website `wasana.web.id`.
class AppUpdateRemoteDataSource {
  AppUpdateRemoteDataSource({Dio? dio, String? manifestUrl})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: AppConfig.updateCheckTimeout,
              receiveTimeout: AppConfig.updateCheckTimeout,
              sendTimeout: AppConfig.updateCheckTimeout,
              headers: const <String, dynamic>{
                'Accept': 'application/json',
                'Cache-Control': 'no-cache',
              },
            ),
          ),
      _manifestUrl = manifestUrl ?? AppConfig.updateManifestUrl;

  final Dio _dio;
  final String _manifestUrl;

  Future<AppUpdateInfo> fetchLatestManifest() async {
    final response = await _dio.get<dynamic>(_manifestUrl);
    return AppUpdateManifestValidator.parseAndValidate(response.data);
  }
}
