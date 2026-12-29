import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Interceptor untuk menyematkan Bearer token Sanctum secara terpusat
/// dan membersihkan sesi lokal apabila server mengembalikan HTTP `401`.
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor({
    required this.tokenReader,
    required this.onUnauthorized,
  });

  final Future<String?> Function() tokenReader;
  final FutureOr<void> Function() onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenReader();
    if (token != null && token.trim().isNotEmpty) {
      options.headers['Authorization'] = 'Bearer ${token.trim()}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final isPublicAuthAttempt =
        path.endsWith('/login') || path.endsWith('/register');

    if (statusCode == 401 && !isPublicAuthAttempt) {
      await onUnauthorized();
    }
    handler.next(err);
  }
}

/// Interceptor logging aman khusus development (`!kReleaseMode && !isProduction`).
///
/// Header `Authorization` dan field password/token selalu disensor sebelum log.
class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor({void Function(String line)? logger})
    : _logger = logger ?? _defaultLogger;

  final void Function(String line) _logger;

  static void _defaultLogger(String line) {
    debugPrint(line);
  }

  bool get _enabled => !kReleaseMode && !AppConfig.isProduction;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_enabled) {
      _logger('[API ->] ${options.method} ${options.path}');
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (_enabled) {
      _logger(
        '[API <-] ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.path}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_enabled) {
      _logger(
        '[API !!] ${err.response?.statusCode ?? err.type.name} '
        '${err.requestOptions.method} ${err.requestOptions.path}',
      );
    }
    handler.next(err);
  }
}
