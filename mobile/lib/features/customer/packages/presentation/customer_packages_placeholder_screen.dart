import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder daftar paket layanan (`/packages`), siap diintegrasikan pada PHASE 8.
class CustomerPackagesPlaceholderScreen extends StatelessWidget {
  const CustomerPackagesPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderFeaturePage(
      appBarTitle: 'Paket Layanan',
      sectionTitle: 'Daftar Paket Pernikahan',
      description:
          'Daftar paket, harga Rupiah, jumlah crew, dan fasilitas akan dimuat '
          'secara dinamis dari `GET /api/v1/packages` pada PHASE 8 tanpa '
          'menanam data harga permanen di aplikasi.',
      phaseLabel: 'PHASE 7 FOUNDATION • PAKET',
      icon: Icons.diamond_outlined,
      plannedFeatures: const <String>[
        'Menampilkan paket aktif beserta harga Rupiah terformat (`Rp1.500.000`).',
        'Pratinjau fasilitas terurut sesuai `sort_order` backend.',
        'Navigasi langsung ke halaman detail paket & pengajuan booking.',
      ],
      primaryActionLabel: 'Buka Rute Detail Paket (Demo Rute)',
      onPrimaryAction: () => context.push(AppRoutes.packageDetailPath(1)),
      secondaryActionLabel: 'Hubungi WASANA',
      onSecondaryAction: () => context.push(AppRoutes.contact),
    );
  }
}
