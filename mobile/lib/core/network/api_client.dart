import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/api_error_mapper.dart';
import '../storage/secure_storage_service.dart';
import 'api_exceptions.dart';
import 'api_interceptors.dart';
import 'api_response.dart';

/// Klien HTTP terpusat berbasis [Dio] untuk seluruh komunikasi ke Laravel `/api/v1`.
class ApiClient {
  ApiClient({
    required SecureStorageService storageService,
    FutureOr<void> Function()? onUnauthorized,
    String? baseUrl,
    Dio? dio,
    List<Interceptor> extraInterceptors = const <Interceptor>[],
  }) : _dio =
           dio ??
           _createDefaultDio(
             baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
             storageService: storageService,
             onUnauthorized: onUnauthorized ?? storageService.clearSession,
             extraInterceptors: extraInterceptors,
           );

  final Dio _dio;

  Dio get rawDio => _dio;

  static Dio _createDefaultDio({
    required String baseUrl,
    required SecureStorageService storageService,
    required FutureOr<void> Function() onUnauthorized,
    required List<Interceptor> extraInterceptors,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: AppConfig.connectTimeout,
        sendTimeout: AppConfig.sendTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        headers: const <String, dynamic>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.addAll(<Interceptor>[
      AuthTokenInterceptor(
        tokenReader: storageService.readToken,
        onUnauthorized: onUnauthorized,
      ),
      ...extraInterceptors,
      SafeLoggingInterceptor(),
    ]);

    return dio;
  }

  Future<ApiResponse<T>> get<T>(
    String path, {
    required T Function(dynamic rawData) decoder,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    required T Function(dynamic rawData) decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    required T Function(dynamic rawData) decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    required T Function(dynamic rawData) decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    required T Function(dynamic rawData) decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> _request<T>(
    Future<Response<dynamic>> Function() executor, {
    required T Function(dynamic rawData) decoder,
  }) async {
    try {
      final response = await executor();
      final body = response.data;
      if (body is Map<String, dynamic>) {
        return ApiResponse<T>.fromJson(body, decoder);
      }
      if (body is Map) {
        return ApiResponse<T>.fromJson(
          Map<String, dynamic>.from(body),
          decoder,
        );
      }
      throw const ApiException(
        type: ApiExceptionType.server,
        message: 'Format respons server tidak dikenali.',
      );
    } on DioException catch (error) {
      throw ApiErrorMapper.mapDioException(error);
    }
  }
}
