import '../../../../core/utils/validators.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import 'booking_remote_data_source.dart';

/// Repository pemesanan customer (`POST /bookings`, `GET /my-bookings`, detail).
class BookingRepository {
  BookingRepository(this._remote);

  final BookingRemoteDataSource _remote;

  /// Mengirim permintaan booking dengan header `Idempotency-Key` tanpa harga client.
  Future<BookingModel> createBooking({
    required BookingDraft draft,
    required String idempotencyKey,
  }) {
    final normalizedPhone = Validators.normalizePhone(draft.phone);
    final trimmedNotes = draft.notes?.trim();

    final payload = <String, dynamic>{
      'package_id': draft.packageItem.id,
      'bride_name': draft.brideName.trim(),
      'groom_name': draft.groomName.trim(),
      'phone': normalizedPhone,
      'event_type': draft.eventType.trim(),
      'event_date': draft.eventDate.trim(),
      'event_time': draft.eventTime.trim(),
      'venue': draft.venue.trim(),
      'venue_address': draft.venueAddress.trim(),
      if (trimmedNotes != null && trimmedNotes.isNotEmpty)
        'notes': trimmedNotes,
    };

    return _remote.createBooking(
      payload: payload,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<PaginatedBookingsResult> fetchMyBookings({
    BookingStatus? status,
    int page = 1,
    int perPage = 12,
  }) {
    return _remote.getMyBookings(status: status, page: page, perPage: perPage);
  }

  Future<BookingModel> fetchMyBookingDetail(int id) =>
      _remote.getMyBookingDetail(id);
}
