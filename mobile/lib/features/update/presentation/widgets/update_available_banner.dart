import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/app_update_info.dart';
import '../app_update_providers.dart';

/// Slot banner pembaruan terintegrasi dengan [appUpdateProvider] agar dapat
/// digunakan bersama di Beranda Customer maupun Dashboard Admin tanpa duplikasi.
class UpdateAvailableBannerSlot extends ConsumerWidget {
  const UpdateAvailableBannerSlot({
    this.bottomSpacing = WasanaSpacing.md,
    super.key,
  });

  final double bottomSpacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateState = ref.watch(appUpdateProvider);
    final update = updateState.availableUpdate;
    if (!updateState.shouldShowBanner || update == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: UpdateAvailableBanner(
        update: update,
        isMandatory: updateState.isMandatory,
        onDownload: () async {
          final launched = await ref
              .read(appUpdateProvider.notifier)
              .launchApkDownload(update);
          if (!launched && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Tidak dapat membuka browser untuk mengunduh APK pembaruan.',
                ),
              ),
            );
          }
        },
        onDismiss: updateState.isMandatory
            ? null
            : () => ref
                  .read(appUpdateProvider.notifier)
                  .dismissForSession(update.versionCode),
      ),
    );
  }
}

/// Banner non-intrusif ketika versi Direct APK WASANA yang lebih baru tersedia.
class UpdateAvailableBanner extends StatelessWidget {
  const UpdateAvailableBanner({
    required this.update,
    required this.isMandatory,
    required this.onDownload,
    this.onDismiss,
    super.key,
  });

  final AppUpdateInfo update;
  final bool isMandatory;
  final VoidCallback onDownload;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? WasanaColors.adminSurfaceElevated
        : WasanaColors.brandCream;
    final borderColor = WasanaColors.brandGold.withValues(alpha: 0.55);
    final titleColor = isDark
        ? WasanaColors.brandCream
        : WasanaColors.brandDarkBrown;

    return Container(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: WasanaRadii.cardRadius,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: WasanaColors.brandGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.system_update_rounded,
              color: WasanaColors.brandGold,
              size: 22,
            ),
          ),
          const SizedBox(width: WasanaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isMandatory
                      ? 'Pembaruan Wajib v${update.versionName}'
                      : 'Versi Baru WASANA v${update.versionName} Tersedia',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${update.releaseNotes.first} (${update.formattedSize})',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: WasanaSpacing.sm),
                Wrap(
                  spacing: WasanaSpacing.sm,
                  runSpacing: WasanaSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: onDownload,
                      style: FilledButton.styleFrom(
                        backgroundColor: WasanaColors.brandGold,
                        foregroundColor: WasanaColors.primaryBlack,
                        padding: const EdgeInsets.symmetric(
                          horizontal: WasanaSpacing.md,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Unduh Sekarang'),
                    ),
                    if (!isMandatory && onDismiss != null)
                      TextButton(
                        onPressed: onDismiss,
                        child: const Text('Nanti'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (!isMandatory && onDismiss != null)
            IconButton(
              tooltip: 'Tutup pengingat sementara',
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded, size: 18),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
