import 'booking_status.dart';
import 'booking_status_log_model.dart';
import 'user_model.dart';

/// DTO booking untuk sisi Customer maupun Admin (`CustomerBookingResource` / `AdminBookingResource`).
class BookingModel {
  const BookingModel({
    required this.id,
    required this.bookingCode,
    required this.status,
    required this.brideName,
    required this.groomName,
    required this.phone,
    required this.eventType,
    required this.eventDate,
    required this.eventTime,
    required this.venue,
    required this.venueAddress,
    required this.packageId,
    required this.packageNameSnapshot,
    required this.packagePriceSnapshot,
    this.statusLabel,
    this.whatsappUrl,
    this.notes,
    this.packageFeaturesSnapshot = const <String>[],
    this.packageCrewCountSnapshot,
    this.statusLogs = const <BookingStatusLogModel>[],
    this.internalNote,
    this.customer,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String bookingCode;
  final BookingStatus status;
  final String? statusLabel;
  final String brideName;
  final String groomName;
  final String phone;
  final String? whatsappUrl;
  final String eventType;
  final String eventDate;
  final String eventTime;
  final String venue;
  final String venueAddress;
  final String? notes;
  final int packageId;
  final String packageNameSnapshot;
  final int packagePriceSnapshot;
  final List<String> packageFeaturesSnapshot;
  final int? packageCrewCountSnapshot;
  final List<BookingStatusLogModel> statusLogs;
  final String? internalNote;
  final UserModel? customer;
  final String? createdAt;
  final String? updatedAt;

  String get coupleName => '$brideName & $groomName';

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final status = BookingStatus.fromApiValue(json['status']?.toString());

    final rawFeatures = json['package_features_snapshot'];
    final features = <String>[];
    if (rawFeatures is List) {
      for (final item in rawFeatures) {
        final text = item?.toString().trim() ?? '';
        if (text.isNotEmpty) {
          features.add(text);
        }
      }
    }

    final rawLogs = json['status_logs'];
    final logs = <BookingStatusLogModel>[];
    if (rawLogs is List) {
      for (final item in rawLogs) {
        if (item is Map<String, dynamic>) {
          logs.add(BookingStatusLogModel.fromJson(item));
        } else if (item is Map) {
          logs.add(
            BookingStatusLogModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    UserModel? customer;
    final rawCustomer = json['customer'];
    if (rawCustomer is Map<String, dynamic>) {
      customer = UserModel.fromJson(rawCustomer);
    } else if (rawCustomer is Map) {
      customer = UserModel.fromJson(Map<String, dynamic>.from(rawCustomer));
    }

    return BookingModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingCode: json['booking_code']?.toString() ?? '',
      status: status,
      statusLabel: json['status_label']?.toString() ?? status.label,
      brideName: json['bride_name']?.toString() ?? '',
      groomName: json['groom_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      whatsappUrl: json['whatsapp_url']?.toString(),
      eventType: json['event_type']?.toString() ?? '',
      eventDate: json['event_date']?.toString() ?? '',
      eventTime: json['event_time']?.toString() ?? '',
      venue: json['venue']?.toString() ?? '',
      venueAddress: json['venue_address']?.toString() ?? '',
      notes: json['notes']?.toString(),
      packageId: (json['package_id'] as num?)?.toInt() ?? 0,
      packageNameSnapshot: json['package_name_snapshot']?.toString() ?? '',
      packagePriceSnapshot:
          (json['package_price_snapshot'] as num?)?.toInt() ?? 0,
      packageFeaturesSnapshot: features,
      packageCrewCountSnapshot: (json['package_crew_count_snapshot'] as num?)
          ?.toInt(),
      statusLogs: logs,
      internalNote: json['internal_note']?.toString(),
      customer: customer,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}
