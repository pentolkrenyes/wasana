import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../update/presentation/app_update_providers.dart';
import '../../home/presentation/public_content_providers.dart';

/// Layar informasi kontak resmi WASANA (`/contact`).
class ContactScreen extends ConsumerWidget {
  const ContactScreen({super.key});

  Future<void> _openWhatsApp(
    BuildContext context,
    WidgetRef ref,
    String phoneNumber,
  ) async {
    final launched = await ref
        .read(whatsappLauncherProvider)
        .openChat(
          phoneNumber: phoneNumber,
          message: WhatsAppLauncher.generalConsultationMessage(),
        );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat membuka aplikasi WhatsApp di perangkat ini.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(publicSettingsProvider).asData?.value;

    final businessName =
        settings?.businessName ?? AppConstants.fullBusinessName;
    final tagline = settings?.tagline ?? AppConstants.tagline;
    final whatsappDisplay =
        settings?.whatsappDisplay ?? AppConstants.whatsappDisplay;
    final whatsappNumber =
        settings?.whatsappNumber ?? AppConstants.whatsappNumber;
    final timezone = settings?.operationalTimezone ?? AppConstants.timezone;

    return Scaffold(
      appBar: AppBar(title: const Text('Kontak WASANA')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(WasanaSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: WasanaSpacing.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppCard(
                    padding: const EdgeInsets.all(WasanaSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          businessName,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: WasanaSpacing.xs),
                        Text(
                          tagline,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const AppDivider(),
                        _ContactRow(
                          icon: Icons.phone_outlined,
                          label: 'WhatsApp Resmi',
                          value: whatsappDisplay,
                        ),
                        _ContactRow(
                          icon: Icons.schedule_outlined,
                          label: 'Operasional',
                          value: settings?.operationalHours != null
                              ? '${settings!.operationalHours} ($timezone)'
                              : 'Zona Waktu $timezone',
                        ),
                        if (settings?.contactEmail != null)
                          _ContactRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: settings!.contactEmail!,
                          ),
                        if (settings?.contactAddress != null)
                          _ContactRow(
                            icon: Icons.location_on_outlined,
                            label: 'Alamat',
                            value: settings!.contactAddress!,
                          ),
                        if (settings?.instagram != null)
                          _ContactRow(
                            icon: Icons.camera_alt_outlined,
                            label: 'Instagram',
                            value: settings!.instagram!,
                          ),
                        if (settings?.tiktok != null)
                          _ContactRow(
                            icon: Icons.music_note_outlined,
                            label: 'TikTok',
                            value: settings!.tiktok!,
                          ),
                        const _ContactRow(
                          icon: Icons.public_outlined,
                          label: 'Halaman Unduh Resmi',
                          value: AppConstants.officialDownloadPageUrl,
                        ),
                        const SizedBox(height: WasanaSpacing.md),
                        PrimaryButton(
                          label: 'Chat via WhatsApp',
                          icon: Icons.chat_outlined,
                          onPressed: () =>
                              _openWhatsApp(context, ref, whatsappNumber),
                        ),
                        const SizedBox(height: WasanaSpacing.xs),
                        OutlineButton(
                          label: 'Buka Halaman Unduh WASANA',
                          icon: Icons.open_in_new_rounded,
                          onPressed: () async {
                            final launched = await ref
                                .read(appUpdateProvider.notifier)
                                .launchReleasePage();
                            if (!launched && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Tidak dapat membuka browser pada perangkat ini.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: WasanaSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: WasanaColors.champagneGold),
          const SizedBox(width: WasanaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: theme.textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
