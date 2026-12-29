import 'package:dio/dio.dart';

import '../network/api_exceptions.dart';

/// Memetakan [DioException] dan respons error Laravel ke [ApiException]
/// berbahasa Indonesia yang ramah pengguna tanpa membocorkan detail teknis.
class ApiErrorMapper {
  const ApiErrorMapper._();

  static ApiException mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          type: ApiExceptionType.timeout,
          message: 'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          type: ApiExceptionType.network,
          message:
              'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          type: ApiExceptionType.network,
          message: 'Koneksi aman tidak dapat diverifikasi. Pastikan sertifikat server valid.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          type: ApiExceptionType.cancelled,
          message: 'Permintaan dibatalkan.',
        );
      case DioExceptionType.badResponse:
        return mapHttpResponse(
          statusCode: error.response?.statusCode,
          data: error.response?.data,
        );
      case DioExceptionType.unknown:
        return const ApiException(
          type: ApiExceptionType.unknown,
          message: 'Terjadi gangguan jaringan yang tidak terduga.',
        );
    }
  }

  static ApiException mapHttpResponse({
    required int? statusCode,
    required dynamic data,
  }) {
    final payload = _extractMap(data);
    final serverMessage = _cleanServerMessage(payload?['message']);
    final errorCode = payload?['code']?.toString();
    final fieldErrors = _extractFieldErrors(payload?['errors']);

    switch (statusCode) {
      case 401:
        return ApiException(
          type: ApiExceptionType.unauthorized,
          statusCode: statusCode,
          errorCode: errorCode,
          message:
              serverMessage ??
              'Sesi Anda telah berakhir. Silakan masuk kembali.',
        );
      case 403:
        return ApiException(
          type: ApiExceptionType.forbidden,
          statusCode: statusCode,
          errorCode: errorCode,
          message:
              serverMessage ??
              'Anda tidak memiliki izin untuk mengakses tindakan ini.',
        );
      case 404:
        return ApiException(
          type: ApiExceptionType.notFound,
          statusCode: statusCode,
          errorCode: errorCode,
          message: serverMessage ?? 'Data yang diminta tidak ditemukan.',
        );
      case 409:
        return ApiException(
          type: ApiExceptionType.conflict,
          statusCode: statusCode,
          errorCode: errorCode,
          message:
              serverMessage ??
              'Permintaan tidak dapat diproses karena terjadi konflik data.',
        );
      case 422:
        final firstFieldMsg = fieldErrors.values.expand((e) => e).firstOrNull;
        return ApiException(
          type: ApiExceptionType.validation,
          statusCode: statusCode,
          errorCode: errorCode,
          fieldErrors: fieldErrors,
          message:
              firstFieldMsg ??
              serverMessage ??
              'Periksa kembali data yang Anda masukkan.',
        );
      case 429:
        return ApiException(
          type: ApiExceptionType.rateLimited,
          statusCode: statusCode,
          errorCode: errorCode,
          message: serverMessage ?? 'Terlalu banyak percobaan. Silakan tunggu sebentar lalu coba lagi.',
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ApiException(
            type: ApiExceptionType.server,
            statusCode: statusCode,
            errorCode: errorCode,
            message:
                'Layanan sedang mengalami kendala. Silakan coba lagi nanti.',
          );
        }
        return ApiException(
          type: ApiExceptionType.unknown,
          statusCode: statusCode,
          errorCode: errorCode,
          message:
              serverMessage ??
              'Permintaan belum dapat diproses saat ini. Silakan coba lagi.',
        );
    }
  }

  static Map<String, dynamic>? _extractMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  static String? _cleanServerMessage(dynamic value) {
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    // Hindari menampilkan pesan stack trace atau SQL mentah jika terjadi error tak terduga.
    final lower = trimmed.toLowerCase();
    if (lower.contains('sqlstate') ||
        lower.contains('stack trace') ||
        lower.contains('exception in')) {
      return null;
    }
    return trimmed;
  }

  static Map<String, List<String>> _extractFieldErrors(dynamic rawErrors) {
    if (rawErrors is! Map) {
      return const <String, List<String>>{};
    }
    final parsed = <String, List<String>>{};
    rawErrors.forEach((key, value) {
      final field = key.toString();
      if (value is List) {
        final messages = value
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
        if (messages.isNotEmpty) {
          parsed[field] = messages;
        }
      } else if (value != null) {
        final text = value.toString().trim();
        if (text.isNotEmpty) {
          parsed[field] = <String>[text];
        }
      }
    });
    return parsed;
  }
}
