import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import '../../../../shared/models/package_model.dart';

/// Draft pemesanan customer yang divalidasi sebelum dikirim ke backend.
class BookingDraft {
  const BookingDraft({
    required this.packageItem,
    required this.brideName,
    required this.groomName,
    required this.phone,
    required this.eventType,
    required this.eventDate,
    required this.eventTime,
    required this.venue,
    required this.venueAddress,
    this.notes,
  });

  final PackageModel packageItem;
  final String brideName;
  final String groomName;
  final String phone;
  final String eventType;
  final String eventDate;
  final String eventTime;
  final String venue;
  final String venueAddress;
  final String? notes;

  String get coupleName => '${brideName.trim()} & ${groomName.trim()}';

  /// Signature kanonis untuk memastikan retry memakai `Idempotency-Key` yang sama,
  /// sementara perubahan data atau booking baru memakai key baru.
  String get payloadSignature {
    final cleanNotes = notes?.trim() ?? '';
    return <String>[
      '${packageItem.id}',
      brideName.trim(),
      groomName.trim(),
      phone.trim(),
      eventType.trim(),
      eventDate.trim(),
      eventTime.trim(),
      venue.trim(),
      venueAddress.trim(),
      cleanNotes,
    ].join('|');
  }
}

class PaginatedBookingsResult {
  const PaginatedBookingsResult({required this.items, required this.meta});

  final List<BookingModel> items;
  final PaginationMeta? meta;
}

/// Sumber data jarak jauh untuk pemesanan & riwayat booking customer.
class BookingRemoteDataSource {
  BookingRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<BookingModel> createBooking({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async {
    final response = await _apiClient.post<BookingModel>(
      '/bookings',
      data: payload,
      options: Options(
        headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
      ),
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return BookingModel.fromJson(map);
      },
    );
    return response.data;
  }

  Future<PaginatedBookingsResult> getMyBookings({
    BookingStatus? status,
    int page = 1,
    int perPage = 12,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (status != null) {
      query['status'] = status.apiValue;
    }

    final response = await _apiClient.get<List<BookingModel>>(
      '/my-bookings',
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

    return PaginatedBookingsResult(items: response.data, meta: response.meta);
  }

  Future<BookingModel> getMyBookingDetail(int id) async {
    final response = await _apiClient.get<BookingModel>(
      '/my-bookings/$id',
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
