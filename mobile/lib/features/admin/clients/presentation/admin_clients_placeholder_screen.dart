import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder daftar klien admin (`/admin/clients`) untuk PHASE 9.
class AdminClientsPlaceholderScreen extends StatelessWidget {
  const AdminClientsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderFeaturePage(
      appBarTitle: 'Data Klien',
      sectionTitle: 'Daftar & Riwayat Calon Pengantin',
      description:
          'Pencarian dan detail riwayat booking customer (read-only) akan '
          'terhubung ke `GET /api/v1/admin/clients` pada PHASE 9.',
      phaseLabel: 'PHASE 7 FOUNDATION • ADMIN KLIEN',
      icon: Icons.people_outline_rounded,
      plannedFeatures: <String>[
        'Menampilkan akun `customer` beserta total & ringkasan booking.',
        'Pencarian nama, nomor WhatsApp, dan email klien.',
        'Tombol WhatsApp langsung untuk menghubungi calon pengantin.',
      ],
    );
  }
}
