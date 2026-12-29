/// Metadata pagination standar dari Laravel REST API WASANA.
class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
    this.from,
    this.to,
  });

  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  final int? from;
  final int? to;

  bool get hasMore => currentPage < lastPage;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 15,
      total: (json['total'] as num?)?.toInt() ?? 0,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      from: (json['from'] as num?)?.toInt(),
      to: (json['to'] as num?)?.toInt(),
    );
  }
}

/// Envelope response standar `/api/v1` (`success`, `message`, `data`, `meta`).
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    required this.data,
    this.meta,
  });

  final bool success;
  final String message;
  final T data;
  final PaginationMeta? meta;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic rawData) decoder,
  ) {
    final rawMeta = json['meta'];
    PaginationMeta? meta;
    if (rawMeta is Map<String, dynamic>) {
      meta = PaginationMeta.fromJson(rawMeta);
    } else if (rawMeta is Map) {
      meta = PaginationMeta.fromJson(Map<String, dynamic>.from(rawMeta));
    }

    return ApiResponse<T>(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: decoder(json['data']),
      meta: meta,
    );
  }
}
