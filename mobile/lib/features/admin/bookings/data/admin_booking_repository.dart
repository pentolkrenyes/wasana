import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import 'admin_booking_remote_data_source.dart';

/// Repository manajemen booking admin WASANA.
class AdminBookingRepository {
  AdminBookingRepository(this._remote);

  final AdminBookingRemoteDataSource _remote;

  Future<PaginatedAdminBookingsResult> fetchBookings({
    String? search,
    BookingStatus? status,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int perPage = 15,
  }) {
    return _remote.getBookings(
      search: search,
      status: status,
      dateFrom: dateFrom,
      dateTo: dateTo,
      page: page,
      perPage: perPage,
    );
  }

  Future<BookingModel> fetchBookingDetail(int id) =>
      _remote.getBookingDetail(id);

  Future<BookingModel> updateStatus({
    required int id,
    required BookingStatus status,
    String? note,
    bool includeInternalNote = false,
    String? internalNote,
  }) {
    return _remote.updateStatus(
      id: id,
      status: status,
      note: note,
      includeInternalNote: includeInternalNote,
      internalNote: internalNote,
    );
  }
}
