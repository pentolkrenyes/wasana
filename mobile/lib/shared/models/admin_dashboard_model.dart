import 'booking_status.dart';

/// Ringkasan statistik agregat dari `GET /api/v1/admin/dashboard`.
class AdminDashboardStatistics {
  const AdminDashboardStatistics({
    required this.totalClients,
    required this.totalBookings,
    required this.activeBookings,
    required this.pendingBookings,
    required this.contactedBookings,
    required this.negotiationBookings,
    required this.waitingConfirmationBookings,
    required this.confirmedBookings,
    required this.completedBookings,
    required this.cancelledBookings,
    required this.upcomingEvents,
    required this.activePackages,
  });

  final int totalClients;
  final int totalBookings;
  final int activeBookings;
  final int pendingBookings;
  final int contactedBookings;
  final int negotiationBookings;
  final int waitingConfirmationBookings;
  final int confirmedBookings;
  final int completedBookings;
  final int cancelledBookings;
  final int upcomingEvents;
  final int activePackages;

  factory AdminDashboardStatistics.fromJson(Map<String, dynamic> json) {
    int readInt(String key) => (json[key] as num?)?.toInt() ?? 0;

    return AdminDashboardStatistics(
      totalClients: readInt('total_clients'),
      totalBookings: readInt('total_bookings'),
      activeBookings: readInt('active_bookings'),
      pendingBookings: readInt('pending_bookings'),
      contactedBookings: readInt('contacted_bookings'),
      negotiationBookings: readInt('negotiation_bookings'),
      waitingConfirmationBookings: readInt('waiting_confirmation_bookings'),
      confirmedBookings: readInt('confirmed_bookings'),
      completedBookings: readInt('completed_bookings'),
      cancelledBookings: readInt('cancelled_bookings'),
      upcomingEvents: readInt('upcoming_events'),
      activePackages: readInt('active_packages'),
    );
  }
}

class BookingStatusCount {
  const BookingStatusCount({
    required this.status,
    required this.label,
    required this.count,
  });

  final BookingStatus status;
  final String label;
  final int count;

  factory BookingStatusCount.fromJson(Map<String, dynamic> json) {
    final status = BookingStatus.fromApiValue(json['status']?.toString());
    return BookingStatusCount(
      status: status,
      label: json['label']?.toString() ?? status.label,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class RecentBookingItem {
  const RecentBookingItem({
    required this.id,
    required this.bookingCode,
    required this.coupleName,
    required this.eventDate,
    required this.packageNameSnapshot,
    required this.packagePriceSnapshot,
    required this.status,
    this.statusLabel,
    this.createdAt,
  });

  final int id;
  final String bookingCode;
  final String coupleName;
  final String eventDate;
  final String packageNameSnapshot;
  final int packagePriceSnapshot;
  final BookingStatus status;
  final String? statusLabel;
  final String? createdAt;

  factory RecentBookingItem.fromJson(Map<String, dynamic> json) {
    final status = BookingStatus.fromApiValue(json['status']?.toString());
    return RecentBookingItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingCode: json['booking_code']?.toString() ?? '',
      coupleName: json['couple_name']?.toString() ?? '',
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

class UpcomingEventItem {
  const UpcomingEventItem({
    required this.id,
    required this.bookingCode,
    required this.coupleName,
    required this.eventDate,
    required this.eventTime,
    required this.venue,
    required this.packageNameSnapshot,
    required this.status,
    this.statusLabel,
  });

  final int id;
  final String bookingCode;
  final String coupleName;
  final String eventDate;
  final String eventTime;
  final String venue;
  final String packageNameSnapshot;
  final BookingStatus status;
  final String? statusLabel;

  factory UpcomingEventItem.fromJson(Map<String, dynamic> json) {
    final status = BookingStatus.fromApiValue(json['status']?.toString());
    return UpcomingEventItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingCode: json['booking_code']?.toString() ?? '',
      coupleName: json['couple_name']?.toString() ?? '',
      eventDate: json['event_date']?.toString() ?? '',
      eventTime: json['event_time']?.toString() ?? '',
      venue: json['venue']?.toString() ?? '',
      packageNameSnapshot: json['package_name_snapshot']?.toString() ?? '',
      status: status,
      statusLabel: json['status_label']?.toString() ?? status.label,
    );
  }
}

class AdminDashboardModel {
  const AdminDashboardModel({
    required this.statistics,
    required this.statusSummary,
    required this.recentBookings,
    required this.upcomingEvents,
  });

  final AdminDashboardStatistics statistics;
  final List<BookingStatusCount> statusSummary;
  final List<RecentBookingItem> recentBookings;
  final List<UpcomingEventItem> upcomingEvents;

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    final statsMap = json['statistics'] is Map
        ? Map<String, dynamic>.from(json['statistics'] as Map)
        : const <String, dynamic>{};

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

    final rawRecent = json['recent_bookings'];
    final recent = <RecentBookingItem>[];
    if (rawRecent is List) {
      for (final item in rawRecent) {
        if (item is Map) {
          recent.add(
            RecentBookingItem.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawUpcoming = json['upcoming_events'];
    final upcoming = <UpcomingEventItem>[];
    if (rawUpcoming is List) {
      for (final item in rawUpcoming) {
        if (item is Map) {
          upcoming.add(
            UpcomingEventItem.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return AdminDashboardModel(
      statistics: AdminDashboardStatistics.fromJson(statsMap),
      statusSummary: summary,
      recentBookings: recent,
      upcomingEvents: upcoming,
    );
  }
}
