import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder daftar Booking Saya (`/my-bookings`) untuk Customer terautentikasi.
class CustomerBookingsPlaceholderScreen extends StatelessWidget {
  const CustomerBookingsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderFeaturePage(
      appBarTitle: 'Booking Saya',
      sectionTitle: 'Riwayat & Status Booking',
      description:
          'Daftar pengajuan booking milik akun yang login akan diambil dari '
          '`GET /api/v1/my-bookings` beserta status real-time pada PHASE 8.',
      phaseLabel: 'PHASE 7 FOUNDATION • BOOKING CUSTOMER',
      icon: Icons.calendar_today_outlined,
      plannedFeatures: const <String>[
        'Menampilkan kode booking (`WSN-...`), tanggal acara, dan snapshot paket.',
        'Badge status konsisten untuk seluruh 7 tahap proses booking.',
        'Pembaruan data melalui pull-to-refresh (tanpa push notification di MVP).',
      ],
      primaryActionLabel: 'Buka Rute Detail Booking (Demo Rute)',
      onPrimaryAction: () => context.push(AppRoutes.myBookingDetailPath(1)),
    );
  }
}
