import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../shared/models/package_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';
import 'app_card.dart';
import 'outline_button.dart';
import 'primary_button.dart';

/// Header foto paket yang mem-blur dan memudarkan tepi bawah ke warna permukaan kartu.
class PackageHeaderPhoto extends StatelessWidget {
  const PackageHeaderPhoto({
    required this.height,
    required this.surfaceColor,
    required this.child,
    this.overlayChildren = const <Widget>[],
    super.key,
  });

  final double height;
  final Color surfaceColor;
  final Widget child;
  final List<Widget> overlayChildren;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          child,
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: <double>[0.45, 0.72, 1.0],
              colors: <Color>[Colors.transparent, Colors.white70, Colors.white],
            ).createShader(bounds),
            blendMode: BlendMode.dstIn,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
              child: child,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const <double>[0.50, 0.74, 0.90, 1.0],
                colors: <Color>[
                  surfaceColor.withValues(alpha: 0.0),
                  surfaceColor.withValues(alpha: 0.34),
                  surfaceColor.withValues(alpha: 0.84),
                  surfaceColor,
                ],
              ),
            ),
          ),
          ...overlayChildren,
        ],
      ),
    );
  }
}

/// Kartu tampilan paket wedding WASANA (Aruna, Maheswara, Paramita, dll.).
class PackageCard extends StatelessWidget {
  const PackageCard({
    required this.packageItem,
    super.key,
    this.onTap,
    this.onViewDetail,
    this.onBook,
    this.badgeText,
    this.maxPreviewFeatures = 3,
  });

  final PackageModel packageItem;
  final VoidCallback? onTap;
  final VoidCallback? onViewDetail;
  final VoidCallback? onBook;
  final String? badgeText;
  final int maxPreviewFeatures;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardTheme.color ?? theme.colorScheme.surface;
    final previewFeatures = packageItem.features
        .take(maxPreviewFeatures)
        .toList(growable: false);
    final remainingCount = packageItem.features.length - previewFeatures.length;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      backgroundColor: surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _PackageMediaHeader(
            packageItem: packageItem,
            surfaceColor: surfaceColor,
            badgeText: badgeText,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WasanaSpacing.md,
              WasanaSpacing.sm,
              WasanaSpacing.md,
              WasanaSpacing.md,
            ),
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
                if (onViewDetail != null || onBook != null) ...<Widget>[
                  const SizedBox(height: WasanaSpacing.md),
                  Row(
                    children: <Widget>[
                      if (onViewDetail != null)
                        Expanded(
                          child: OutlineButton(
                            label: 'Lihat Detail',
                            height: 44,
                            padding: const EdgeInsets.symmetric(
                              horizontal: WasanaSpacing.sm,
                              vertical: WasanaSpacing.xs,
                            ),
                            onPressed: onViewDetail,
                          ),
                        ),
                      if (onViewDetail != null && onBook != null)
                        const SizedBox(width: WasanaSpacing.sm),
                      if (onBook != null)
                        Expanded(
                          child: PrimaryButton(
                            label: 'Booking',
                            height: 44,
                            padding: const EdgeInsets.symmetric(
                              horizontal: WasanaSpacing.sm,
                              vertical: WasanaSpacing.xs,
                            ),
                            onPressed: onBook,
                          ),
                        ),
                    ],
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
  const _PackageMediaHeader({
    required this.packageItem,
    required this.surfaceColor,
    this.badgeText,
  });

  final PackageModel packageItem;
  final Color surfaceColor;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final hasImage =
        !packageItem.isPlaceholderImage &&
        packageItem.imageUrl != null &&
        packageItem.imageUrl!.trim().isNotEmpty;

    final Widget cover = hasImage
        ? Image.network(
            packageItem.imageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _PackagePlaceholderCover(),
          )
        : const _PackagePlaceholderCover();

    return PackageHeaderPhoto(
      height: 168,
      surfaceColor: surfaceColor,
      overlayChildren: <Widget>[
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
      child: cover,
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
          padding: const EdgeInsets.fromLTRB(
            WasanaSpacing.md,
            WasanaSpacing.md,
            WasanaSpacing.md,
            WasanaSpacing.lg,
          ),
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
