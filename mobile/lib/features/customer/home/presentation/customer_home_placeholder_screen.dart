import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/outline_button.dart';
import '../../../../core/widgets/wasana_wordmark.dart';
import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder layar Beranda Customer (`/home`), siap diintegrasikan pada PHASE 8.
class CustomerHomePlaceholderScreen extends StatelessWidget {
  const CustomerHomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderFeaturePage(
      appBarTitle: AppConstants.appName,
      sectionTitle: 'Beranda WASANA Wedding Organizer',
      description:
          'Kerangka beranda calon pengantin siap dihubungkan dengan endpoint '
          'publik `/api/v1/settings`, `/api/v1/packages`, dan `/api/v1/gallery` '
          'pada PHASE 8.',
      phaseLabel: 'PHASE 7 FOUNDATION • BERANDA',
      icon: Icons.home_outlined,
      plannedFeatures: const <String>[
        'Profil singkat & tagline resmi WASANA dari backend settings.',
        'Sorotan paket layanan aktif langsung dari database MySQL.',
        'Galeri dokumentasi terkurasi & tombol konsultasi WhatsApp.',
      ],
      primaryActionLabel: 'Lihat Menu Paket',
      onPrimaryAction: () => context.go(AppRoutes.packages),
      secondaryActionLabel: 'Informasi Kontak WASANA',
      onSecondaryAction: () => context.push(AppRoutes.contact),
      extraContent: AppCard(
        padding: const EdgeInsets.all(WasanaSpacing.lg),
        child: Column(
          children: <Widget>[
            const WasanaWordmark(
              tone: WasanaWordmarkTone.darkOnLight,
              showMonogram: false,
              showSubtitle: true,
              showTagline: true,
              titleFontSize: 22,
            ),
            const SizedBox(height: WasanaSpacing.sm),
            OutlineButton(
              label: 'Buka Halaman Welcome',
              onPressed: () => context.go(AppRoutes.welcome),
              fullWidth: false,
            ),
          ],
        ),
      ),
    );
  }
}
