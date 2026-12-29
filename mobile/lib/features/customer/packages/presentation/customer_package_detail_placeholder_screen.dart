import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder halaman detail paket (`/packages/:id`) pada PHASE 7.
class CustomerPackageDetailPlaceholderScreen extends StatelessWidget {
  const CustomerPackageDetailPlaceholderScreen({
    required this.packageId,
    super.key,
  });

  final String packageId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderFeaturePage(
      appBarTitle: 'Detail Paket',
      sectionTitle: 'Detail Paket #$packageId',
      description:
          'Layar ini dipersiapkan untuk memuat detail lengkap paket dari '
          '`GET /api/v1/packages/$packageId` pada PHASE 8.',
      phaseLabel: 'PHASE 7 FOUNDATION • DETAIL PAKET',
      icon: Icons.auto_awesome_outlined,
      plannedFeatures: const <String>[
        'Menampilkan foto paket, deskripsi lengkap, dan jumlah crew.',
        'Menampilkan daftar fasilitas lengkap secara terurut.',
        'Tombol lanjut ke formulir pengajuan booking bagi akun terautentikasi.',
      ],
      primaryActionLabel: 'Kembali',
      onPrimaryAction: () => context.pop(),
    );
  }
}
