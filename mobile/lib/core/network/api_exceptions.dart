/// Kategori error jaringan/API yang dipetakan untuk lapisan UI WASANA.
enum ApiExceptionType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  conflict,
  rateLimited,
  server,
  cancelled,
  unknown,
}

/// Representasi error API yang aman untuk ditampilkan kepada pengguna akhir.
class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
    this.errorCode,
    this.fieldErrors = const <String, List<String>>{},
  });

  final ApiExceptionType type;
  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, List<String>> fieldErrors;

  bool get isNetworkError => type == ApiExceptionType.network;
  bool get isTimeout => type == ApiExceptionType.timeout;
  bool get isUnauthorized => type == ApiExceptionType.unauthorized;
  bool get isValidationError => type == ApiExceptionType.validation;
  bool get isConflict => type == ApiExceptionType.conflict;

  /// Mengambil pesan error pertama untuk field form tertentu bila ada.
  String? firstFieldError(String fieldName) {
    final errors = fieldErrors[fieldName];
    if (errors == null || errors.isEmpty) {
      return null;
    }
    return errors.first;
  }

  @override
  String toString() =>
      'ApiException($type, status: $statusCode, message: $message)';
}
