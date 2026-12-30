import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../data/app_update_repository.dart';
import '../../domain/app_update_info.dart';
import '../app_update_providers.dart';
import 'update_available_dialog.dart';

/// Kartu informasi versi aplikasi & tombol pemeriksaan pembaruan manual
/// yang digunakan bersama pada halaman Profil Customer maupun Admin.
class UpdateSettingsSection extends ConsumerStatefulWidget {
  const UpdateSettingsSection({super.key});

  @override
  ConsumerState<UpdateSettingsSection> createState() =>
      _UpdateSettingsSectionState();
}

class _UpdateSettingsSectionState extends ConsumerState<UpdateSettingsSection> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (mounted) {
        ref.read(appUpdateProvider.notifier).ensureMetadataLoaded();
      }
    });
  }

  Future<void> _launchDownload(AppUpdateInfo update) async {
    final launched = await ref
        .read(appUpdateProvider.notifier)
        .launchApkDownload(update);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat membuka browser untuk mengunduh APK pembaruan.',
          ),
        ),
      );
    }
  }

  Future<void> _launchReleasePage(String? url) async {
    final launched = await ref
        .read(appUpdateProvider.notifier)
        .launchReleasePage(url);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka halaman unduh resmi WASANA.'),
        ),
      );
    }
  }

  Future<void> _handleCheckUpdates() async {
    final AppUpdateCheckResult result = await ref
        .read(appUpdateProvider.notifier)
        .checkManually();
    if (!mounted) {
      return;
    }

    if (result.hasError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result.errorMessage!)));
      return;
    }

    final available = result.availableUpdate;
    if (available != null) {
      ref
          .read(appUpdateProvider.notifier)
          .markDialogShown(available.versionCode);
      await showUpdateAvailableDialog(
        context: context,
        update: available,
        isMandatory: result.isMandatory,
        onDownload: () => _launchDownload(available),
        onOpenReleasePage: () => _launchReleasePage(available.releasePageUrl),
        onLater: () => ref
            .read(appUpdateProvider.notifier)
            .dismissForSession(available.versionCode),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Aplikasi WASANA sudah menggunakan versi terbaru.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updateState = ref.watch(appUpdateProvider);
    final installed = updateState.installedApp;
    final available = updateState.availableUpdate;

    final versionText = installed != null
        ? 'Versi ${installed.formattedVersion}'
        : 'Memuat versi terpasang...';

    final lastCheckedLabel = updateState.lastCheckedAt != null
        ? 'Terakhir diperiksa: ${DateFormatter.formatTimestampWib(updateState.lastCheckedAt!.toIso8601String())}'
        : 'Belum pernah diperiksa';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.system_update_alt_rounded,
                color: WasanaColors.champagneGold,
                size: 20,
              ),
              const SizedBox(width: WasanaSpacing.xs),
              Expanded(
                child: Text(
                  'Pembaruan Aplikasi',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (available != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: WasanaColors.champagneGold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'v${available.versionName} Tersedia',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: WasanaColors.champagneGold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: WasanaSpacing.xs),
          Text(versionText, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 2),
          Text(
            lastCheckedLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (updateState.lastErrorMessage != null) ...<Widget>[
            const SizedBox(height: WasanaSpacing.xs),
            Text(
              updateState.lastErrorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: WasanaColors.error,
              ),
            ),
          ],
          const SizedBox(height: WasanaSpacing.md),
          if (available != null) ...<Widget>[
            PrimaryButton(
              label: 'Unduh Versi ${available.versionName}',
              icon: Icons.download_rounded,
              onPressed: () => _launchDownload(available),
            ),
            const SizedBox(height: WasanaSpacing.xs),
          ],
          OutlineButton(
            label: updateState.isChecking
                ? 'Memeriksa Pembaruan...'
                : 'Periksa Pembaruan',
            icon: Icons.refresh_rounded,
            isLoading: updateState.isChecking,
            onPressed: updateState.isChecking ? null : _handleCheckUpdates,
          ),
        ],
      ),
    );
  }
}
