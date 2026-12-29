import 'booking_status.dart';

/// DTO riwayat perubahan status booking (`booking_status_logs`).
class BookingStatusLogModel {
  const BookingStatusLogModel({
    required this.id,
    required this.newStatus,
    this.oldStatus,
    this.oldStatusLabel,
    this.newStatusLabel,
    this.note,
    this.changedByName,
    this.createdAt,
  });

  final int id;
  final BookingStatus? oldStatus;
  final String? oldStatusLabel;
  final BookingStatus newStatus;
  final String? newStatusLabel;
  final String? note;
  final String? changedByName;
  final String? createdAt;

  factory BookingStatusLogModel.fromJson(Map<String, dynamic> json) {
    final newStatus = BookingStatus.fromApiValue(
      json['new_status']?.toString(),
    );
    final oldStatus = BookingStatus.tryFromApiValue(
      json['old_status']?.toString(),
    );

    String? changedBy;
    final rawChanger = json['changed_by'];
    if (rawChanger is Map) {
      changedBy = rawChanger['name']?.toString();
    } else if (rawChanger is String) {
      changedBy = rawChanger;
    }

    return BookingStatusLogModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      oldStatus: oldStatus,
      oldStatusLabel: json['old_status_label']?.toString() ?? oldStatus?.label,
      newStatus: newStatus,
      newStatusLabel: json['new_status_label']?.toString() ?? newStatus.label,
      note: json['note']?.toString(),
      changedByName: changedBy,
      createdAt: json['created_at']?.toString(),
    );
  }
}
