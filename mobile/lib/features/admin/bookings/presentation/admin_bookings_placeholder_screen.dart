import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder manajemen booking admin (`/admin/bookings`) untuk PHASE 9.
class AdminBookingsPlaceholderScreen extends StatelessWidget {
  const AdminBookingsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderFeaturePage(
      appBarTitle: 'Kelola Booking',
      sectionTitle: 'Manajemen Booking Admin',
      description:
          'Modul pencarian, filter status/tanggal, pengelolaan status, '
          'penanganan konflik tanggal 409, dan catatan internal akan dibangun '
          'pada PHASE 9.',
      phaseLabel: 'PHASE 7 FOUNDATION • ADMIN BOOKING',
      icon: Icons.event_note_outlined,
      plannedFeatures: <String>[
        'Daftar seluruh booking dengan pagination & pencarian kode/pasangan.',
        'Perubahan status sesuai transisi enum `BookingStatus`.',
        'Proteksi konflik tanggal terkonfirmasi (`409 Conflict`).',
      ],
    );
  }
}
