import 'package:material_ui/material_ui.dart';

import '../../shared/models/package_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';
import 'app_card.dart';

/// Kartu tampilan paket wedding WASANA (Aruna, Maheswara, Paramita, dll.).
class PackageCard extends StatelessWidget {
  const PackageCard({
    required this.packageItem,
    super.key,
    this.onTap,
    this.badgeText,
    this.maxPreviewFeatures = 3,
  });

  final PackageModel packageItem;
  final VoidCallback? onTap;
  final String? badgeText;
  final int maxPreviewFeatures;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final previewFeatures = packageItem.features
        .take(maxPreviewFeatures)
        .toList(growable: false);
    final remainingCount = packageItem.features.length - previewFeatures.length;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _PackageMediaHeader(packageItem: packageItem, badgeText: badgeText),
          Padding(
            padding: const EdgeInsets.all(WasanaSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        packageItem.name,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: WasanaSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WasanaSpacing.xs,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? WasanaColors.adminSurfaceElevated
                            : WasanaColors.champagneGoldSoft,
                        borderRadius: WasanaRadii.badgeRadius,
                        border: Border.all(
                          color: WasanaColors.champagneGold.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.groups_outlined,
                            size: 14,
                            color: WasanaColors.champagneGold,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${packageItem.crewCount} Crew',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isDark
                                  ? WasanaColors.champagneGoldLight
                                  : WasanaColors.darkBrown,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: WasanaSpacing.xs),
                Text(
                  'Mulai dari ${CurrencyFormatter.formatRupiah(packageItem.price)}',
                  style: WasanaTypography.priceStyle(
                    context,
                    fontSize: 17,
                    color: isDark
                        ? WasanaColors.champagneGoldLight
                        : WasanaColors.darkBrown,
                  ),
                ),
                if (packageItem.description != null &&
                    packageItem.description!.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: WasanaSpacing.xs),
                  Text(
                    packageItem.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (previewFeatures.isNotEmpty) ...<Widget>[
                  const SizedBox(height: WasanaSpacing.sm),
                  ...previewFeatures.map(
                    (feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              size: 15,
                              color: WasanaColors.champagneGold,
                            ),
                          ),
                          const SizedBox(width: WasanaSpacing.xs),
                          Expanded(
                            child: Text(
                              feature.featureName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (remainingCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '+$remainingCount fasilitas lainnya',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: WasanaColors.champagneGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageMediaHeader extends StatelessWidget {
  const _PackageMediaHeader({required this.packageItem, this.badgeText});

  final PackageModel packageItem;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final hasImage =
        !packageItem.isPlaceholderImage &&
        packageItem.imageUrl != null &&
        packageItem.imageUrl!.trim().isNotEmpty;

    return SizedBox(
      height: 136,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (hasImage)
            Image.network(
              packageItem.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _PackagePlaceholderCover(),
            )
          else
            const _PackagePlaceholderCover(),
          if (badgeText != null && badgeText!.trim().isNotEmpty)
            Positioned(
              top: WasanaSpacing.sm,
              left: WasanaSpacing.sm,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: WasanaSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: WasanaColors.primaryBlack.withValues(alpha: 0.85),
                  borderRadius: WasanaRadii.badgeRadius,
                  border: Border.all(
                    color: WasanaColors.champagneGold,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  badgeText!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: WasanaColors.champagneGoldLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PackagePlaceholderCover extends StatelessWidget {
  const _PackagePlaceholderCover();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: WasanaColors.darkBrown),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(WasanaSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.photo_library_outlined,
                color: WasanaColors.champagneGold,
                size: 28,
              ),
              const SizedBox(height: WasanaSpacing.xxs),
              Text(
                'Foto Paket Placeholder (Belum Diunggah)',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: WasanaColors.champagneGoldLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
