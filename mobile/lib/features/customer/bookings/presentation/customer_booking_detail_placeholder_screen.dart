import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder detail booking customer (`/my-bookings/:id`).
class CustomerBookingDetailPlaceholderScreen extends StatelessWidget {
  const CustomerBookingDetailPlaceholderScreen({
    required this.bookingId,
    super.key,
  });

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderFeaturePage(
      appBarTitle: 'Detail Booking',
      sectionTitle: 'Detail Booking #$bookingId',
      description:
          'Menyiapkan tampilan detail booking milik sendiri dari '
          '`GET /api/v1/my-bookings/$bookingId` pada PHASE 8 (tanpa menampilkan '
          'catatan internal admin).',
      phaseLabel: 'PHASE 7 FOUNDATION • DETAIL BOOKING',
      icon: Icons.receipt_long_outlined,
      plannedFeatures: const <String>[
        'Snapshot nama paket, harga Rupiah, dan fasilitas saat booking dibuat.',
        'Timeline perubahan status dari `booking_status_logs`.',
        'Tombol konsultasi WhatsApp terkait kode booking.',
      ],
      primaryActionLabel: 'Kembali',
      onPrimaryAction: () => context.pop(),
    );
  }
}
