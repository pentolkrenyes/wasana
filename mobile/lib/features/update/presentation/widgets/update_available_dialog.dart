import 'package:material_ui/material_ui.dart';

import '../../../../core/config/asset_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../domain/app_update_info.dart';

/// Dialog resmi pemberitahuan pembaruan Direct APK WASANA.
///
/// Unduhan dibuka melalui browser eksternal dan pemasangan tetap melalui
/// persetujuan pengguna pada Android Package Installer (tidak pernah silent).
Future<void> showUpdateAvailableDialog({
  required BuildContext context,
  required AppUpdateInfo update,
  required bool isMandatory,
  required Future<void> Function() onDownload,
  required Future<void> Function() onOpenReleasePage,
  VoidCallback? onLater,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: !isMandatory,
    builder: (dialogContext) => _UpdateAvailableDialog(
      update: update,
      isMandatory: isMandatory,
      onDownload: () async {
        await onDownload();
        if (dialogContext.mounted && !isMandatory) {
          Navigator.of(dialogContext).pop();
        }
      },
      onOpenReleasePage: onOpenReleasePage,
      onLater: () {
        onLater?.call();
        if (dialogContext.mounted) {
          Navigator.of(dialogContext).pop();
        }
      },
    ),
  );
}

class _UpdateAvailableDialog extends StatelessWidget {
  const _UpdateAvailableDialog({
    required this.update,
    required this.isMandatory,
    required this.onDownload,
    required this.onOpenReleasePage,
    required this.onLater,
  });

  final AppUpdateInfo update;
  final bool isMandatory;
  final Future<void> Function() onDownload;
  final Future<void> Function() onOpenReleasePage;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final releaseDate = DateFormatter.formatShortDate(
      update.releasedAt.toUtc().add(DateFormatter.wibOffset),
    );

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: WasanaRadii.cardRadius),
      titlePadding: const EdgeInsets.fromLTRB(
        WasanaSpacing.lg,
        WasanaSpacing.lg,
        WasanaSpacing.lg,
        WasanaSpacing.xs,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        WasanaSpacing.lg,
        WasanaSpacing.xs,
        WasanaSpacing.lg,
        WasanaSpacing.md,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        WasanaSpacing.lg,
        0,
        WasanaSpacing.lg,
        WasanaSpacing.lg,
      ),
      title: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              AssetConfig.roundedIconAssetPath,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: WasanaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isMandatory
                      ? 'Pembaruan Wajib Tersedia'
                      : 'Pembaruan Aplikasi Tersedia',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Versi ${update.versionName} (Build ${update.versionCode})',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: WasanaColors.champagneGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Dirilis $releaseDate • Ukuran ${update.formattedSize}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: WasanaSpacing.sm),
              Text(
                'Pembaruan pada versi ini:',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              ...update.releaseNotes.map(
                (note) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(
                          Icons.circle,
                          size: 6,
                          color: WasanaColors.champagneGold,
                        ),
                      ),
                      const SizedBox(width: WasanaSpacing.xs),
                      Expanded(
                        child: Text(note, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: WasanaSpacing.sm),
              Container(
                padding: const EdgeInsets.all(WasanaSpacing.sm),
                decoration: BoxDecoration(
                  color: WasanaColors.brandCream.withValues(alpha: 0.45),
                  borderRadius: WasanaRadii.inputRadius,
                  border: Border.all(
                    color: WasanaColors.champagneGold.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Petunjuk Pemasangan Resmi',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: WasanaColors.brandDarkBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '1. Ketuk "Unduh Pembaruan" untuk mengunduh APK resmi dari wasana.web.id.\n'
                      '2. Buka file APK yang selesai diunduh, lalu setujui pemasangan pada Android Package Installer.\n'
                      '3. Data akun dan riwayat booking Anda tetap tersimpan.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: WasanaColors.brandDarkBrown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'SHA-256: ${update.shortSha256}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: WasanaColors.brandDarkBrown,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PrimaryButton(
              label: 'Unduh Pembaruan',
              icon: Icons.download_rounded,
              onPressed: onDownload,
            ),
            const SizedBox(height: WasanaSpacing.xs),
            if (!isMandatory) OutlineButton(label: 'Nanti', onPressed: onLater),
            TextButton(
              onPressed: onOpenReleasePage,
              child: const Text('Buka Halaman Resmi wasana.web.id'),
            ),
          ],
        ),
      ],
    );
  }
}
