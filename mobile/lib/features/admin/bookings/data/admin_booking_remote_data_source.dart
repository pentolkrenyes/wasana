import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';

class PaginatedAdminBookingsResult {
  const PaginatedAdminBookingsResult({required this.items, required this.meta});

  final List<BookingModel> items;
  final PaginationMeta? meta;
}

/// Sumber data jarak jauh manajemen booking admin (`/api/v1/admin/bookings*`).
class AdminBookingRemoteDataSource {
  AdminBookingRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<PaginatedAdminBookingsResult> getBookings({
    String? search,
    BookingStatus? status,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int perPage = 15,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (status != null) {
      query['status'] = status.apiValue;
    }
    if (dateFrom != null && dateFrom.trim().isNotEmpty) {
      query['date_from'] = dateFrom.trim();
    }
    if (dateTo != null && dateTo.trim().isNotEmpty) {
      query['date_to'] = dateTo.trim();
    }

    final response = await _apiClient.get<List<BookingModel>>(
      '/admin/bookings',
      queryParameters: query,
      decoder: (rawData) {
        if (rawData is! List) {
          return const <BookingModel>[];
        }
        return rawData
            .whereType<Map>()
            .map(
              (item) => BookingModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    return PaginatedAdminBookingsResult(
      items: response.data,
      meta: response.meta,
    );
  }

  Future<BookingModel> getBookingDetail(int id) async {
    final response = await _apiClient.get<BookingModel>(
      '/admin/bookings/$id',
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return BookingModel.fromJson(map);
      },
    );
    return response.data;
  }

  Future<BookingModel> updateStatus({
    required int id,
    required BookingStatus status,
    String? note,
    bool includeInternalNote = false,
    String? internalNote,
  }) async {
    final body = <String, dynamic>{'status': status.apiValue};
    final cleanNote = note?.trim();
    if (cleanNote != null && cleanNote.isNotEmpty) {
      body['note'] = cleanNote;
    }
    if (includeInternalNote) {
      final cleanInternal = internalNote?.trim() ?? '';
      body['internal_note'] = cleanInternal.isEmpty ? null : cleanInternal;
    }

    final response = await _apiClient.patch<BookingModel>(
      '/admin/bookings/$id/status',
      data: body,
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return BookingModel.fromJson(map);
      },
    );
    return response.data;
  }
}
