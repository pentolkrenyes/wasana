import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder manajemen paket admin (`/admin/packages`) untuk PHASE 9.
class AdminPackagesPlaceholderScreen extends StatelessWidget {
  const AdminPackagesPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderFeaturePage(
      appBarTitle: 'Kelola Paket',
      sectionTitle: 'Manajemen Paket & Fasilitas',
      description:
          'CRUD paket layanan, pengaturan status aktif/arsip, pengelolaan '
          'fasilitas, dan unggah foto paket akan dihubungkan ke `/api/v1/admin/packages` '
          'pada PHASE 9.',
      phaseLabel: 'PHASE 7 FOUNDATION • ADMIN PAKET',
      icon: Icons.inventory_2_outlined,
      plannedFeatures: <String>[
        'Daftar paket aktif & nonaktif langsung dari database.',
        'Form tambah/edit paket beserta daftar fasilitas terurut.',
        'Arsip aman paket tanpa merusak histori booking lama.',
      ],
    );
  }
}
