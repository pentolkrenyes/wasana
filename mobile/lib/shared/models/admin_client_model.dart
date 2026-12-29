import 'admin_dashboard_model.dart';
import 'booking_model.dart';
import 'booking_status.dart';

class AdminClientLatestBooking {
  const AdminClientLatestBooking({
    required this.id,
    required this.bookingCode,
    required this.eventDate,
    required this.packageNameSnapshot,
    required this.packagePriceSnapshot,
    required this.status,
    this.statusLabel,
    this.createdAt,
  });

  final int id;
  final String bookingCode;
  final String eventDate;
  final String packageNameSnapshot;
  final int packagePriceSnapshot;
  final BookingStatus status;
  final String? statusLabel;
  final String? createdAt;

  factory AdminClientLatestBooking.fromJson(Map<String, dynamic> json) {
    final status = BookingStatus.fromApiValue(json['status']?.toString());
    return AdminClientLatestBooking(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingCode: json['booking_code']?.toString() ?? '',
      eventDate: json['event_date']?.toString() ?? '',
      packageNameSnapshot: json['package_name_snapshot']?.toString() ?? '',
      packagePriceSnapshot:
          (json['package_price_snapshot'] as num?)?.toInt() ?? 0,
      status: status,
      statusLabel: json['status_label']?.toString() ?? status.label,
      createdAt: json['created_at']?.toString(),
    );
  }
}

class AdminClientModel {
  const AdminClientModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.totalBookings,
    this.email,
    this.registeredAt,
    this.latestBooking,
    this.latestBookingAt,
  });

  final int id;
  final String name;
  final String phone;
  final String? email;
  final String? registeredAt;
  final int totalBookings;
  final AdminClientLatestBooking? latestBooking;
  final String? latestBookingAt;

  factory AdminClientModel.fromJson(Map<String, dynamic> json) {
    final rawLatest = json['latest_booking'];
    return AdminClientModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      registeredAt: json['registered_at']?.toString(),
      totalBookings: (json['total_bookings'] as num?)?.toInt() ?? 0,
      latestBooking: rawLatest is Map
          ? AdminClientLatestBooking.fromJson(
              Map<String, dynamic>.from(rawLatest),
            )
          : null,
      latestBookingAt: json['latest_booking_at']?.toString(),
    );
  }
}

class AdminClientDetailModel extends AdminClientModel {
  const AdminClientDetailModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.totalBookings,
    required this.statusSummary,
    required this.bookings,
    super.email,
    super.registeredAt,
    super.latestBooking,
    super.latestBookingAt,
  });

  final List<BookingStatusCount> statusSummary;
  final List<BookingModel> bookings;

  factory AdminClientDetailModel.fromJson(Map<String, dynamic> json) {
    final base = AdminClientModel.fromJson(json);

    final rawSummary = json['status_summary'];
    final summary = <BookingStatusCount>[];
    if (rawSummary is List) {
      for (final item in rawSummary) {
        if (item is Map) {
          summary.add(
            BookingStatusCount.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawBookings = json['bookings'];
    final bookings = <BookingModel>[];
    if (rawBookings is List) {
      for (final item in rawBookings) {
        if (item is Map) {
          bookings.add(BookingModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return AdminClientDetailModel(
      id: base.id,
      name: base.name,
      phone: base.phone,
      email: base.email,
      registeredAt: base.registeredAt,
      totalBookings: base.totalBookings,
      latestBooking: base.latestBooking,
      latestBookingAt: base.latestBookingAt,
      statusSummary: summary,
      bookings: bookings,
    );
  }
}
