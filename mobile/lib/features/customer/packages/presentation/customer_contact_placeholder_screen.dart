import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../shared/widgets/placeholder_page.dart';

/// Placeholder halaman informasi kontak WASANA (`/contact`).
class CustomerContactPlaceholderScreen extends StatelessWidget {
  const CustomerContactPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PlaceholderFeaturePage(
      appBarTitle: 'Kontak WASANA',
      sectionTitle: 'Hubungi ${AppConstants.fullBusinessName}',
      description:
          'Kanal konsultasi langsung WASANA. Pada PHASE 8 halaman ini juga akan '
          'menyinkronkan jam operasional dan tautan media sosial dari `/api/v1/settings`.',
      phaseLabel: 'PHASE 7 FOUNDATION • KONTAK',
      icon: Icons.support_agent_outlined,
      plannedFeatures: const <String>[
        'WhatsApp resmi WASANA: ${AppConstants.whatsappDisplay}',
        'Zona waktu layanan operasional: ${AppConstants.timezone}',
        'Pembukaan WhatsApp eksternal aman setelah tombol ditekan pengguna.',
      ],
      primaryActionLabel: 'Kembali',
      onPrimaryAction: () => context.pop(),
      extraContent: AppCard(
        child: Row(
          children: <Widget>[
            const Icon(Icons.phone_in_talk_outlined),
            const SizedBox(width: WasanaSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('WhatsApp Admin', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    AppConstants.whatsappDisplay,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
