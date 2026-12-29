import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/package_model.dart';
import 'admin_package_providers.dart';

/// Layar detail paket admin (`GET /api/v1/admin/packages/{id}`).
class AdminPackageDetailScreen extends ConsumerStatefulWidget {
  const AdminPackageDetailScreen({required this.packageId, super.key});

  final String packageId;

  @override
  ConsumerState<AdminPackageDetailScreen> createState() =>
      _AdminPackageDetailScreenState();
}

class _AdminPackageDetailScreenState
    extends ConsumerState<AdminPackageDetailScreen> {
  bool _isArchiving = false;

  Future<void> _confirmArchive(PackageModel pkg) async {
    final confirmed = await showWasanaConfirmationDialog(
      context: context,
      title: 'Nonaktifkan / Arsipkan Paket',
      message:
          'Paket "${pkg.name}" akan dinonaktifkan dan disembunyikan dari daftar '
          'pemesanan customer. Snapshot paket dan harga pada booking yang sudah '
          'ada tidak akan berubah.',
      confirmLabel: 'Ya, Nonaktifkan',
      isDestructive: true,
    );

    if (!confirmed || !mounted) {
      return;
    }

    setState(() => _isArchiving = true);
    try {
      final result = await performAdminArchivePackage(ref, id: pkg.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(result.message)));
      }
    } on ApiException catch (error) {
      if (mounted) {
        final msg = error.statusCode == 403
            ? 'Akses ditolak. Hanya admin yang dapat menonaktifkan paket.'
            : error.message;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menonaktifkan paket. Silakan coba lagi.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isArchiving = false);
      }
    }
  }

  String _friendlyError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 403) {
        return 'Akses ditolak. Hanya admin yang dapat membuka detail paket.';
      }
      if (error.statusCode == 404) {
        return 'Paket tidak ditemukan di server.';
      }
      return error.message;
    }
    return 'Gagal memuat detail paket. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final parsedId = int.tryParse(widget.packageId);
    if (parsedId == null || parsedId <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Paket')),
        body: const SafeArea(
          child: EmptyState(
            icon: Icons.diamond_outlined,
            title: 'Paket Tidak Ditemukan',
            message: 'ID paket tidak valid.',
          ),
        ),
      );
    }

    final detailAsync = ref.watch(adminPackageDetailProvider(parsedId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Paket'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Segarkan Detail Paket',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.invalidate(adminPackageDetailProvider(parsedId)),
          ),
        ],
      ),
      body: SafeArea(
        child: detailAsync.when(
          loading: () => const LoadingWidget(message: 'Memuat detail paket...'),
          error: (error, _) => ErrorState(
            message: _friendlyError(error),
            onRetry: () => ref.invalidate(adminPackageDetailProvider(parsedId)),
          ),
          data: (pkg) {
            final theme = Theme.of(context);
            final hasRealImage =
                pkg.imageUrl != null &&
                pkg.imageUrl!.trim().isNotEmpty &&
                !pkg.isPlaceholderImage;

            return RefreshIndicator(
              color: WasanaColors.champagneGold,
              onRefresh: () async {
                ref.invalidate(adminPackageDetailProvider(parsedId));
                await ref.read(adminPackageDetailProvider(parsedId).future);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(WasanaSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: WasanaRadii.cardRadius,
                      child: SizedBox(
                        height: 200,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            if (hasRealImage)
                              Image.network(
                                pkg.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const _DetailImagePlaceholder(),
                              )
                            else
                              const _DetailImagePlaceholder(),
                            if (!hasRealImage)
                              Positioned(
                                bottom: WasanaSpacing.sm,
                                right: WasanaSpacing.sm,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: WasanaSpacing.xs,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: WasanaColors.primaryBlack.withValues(
                                      alpha: 0.78,
                                    ),
                                    borderRadius: WasanaRadii.badgeRadius,
                                  ),
                                  child: Text(
                                    'Gambar Placeholder',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: WasanaColors.adminTextPrimary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: WasanaSpacing.xs,
                            runSpacing: WasanaSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: WasanaSpacing.sm,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: pkg.isActive
                                      ? WasanaColors.success.withValues(
                                          alpha: 0.18,
                                        )
                                      : WasanaColors.error.withValues(
                                          alpha: 0.16,
                                        ),
                                  borderRadius: WasanaRadii.badgeRadius,
                                  border: Border.all(
                                    color: pkg.isActive
                                        ? WasanaColors.success
                                        : WasanaColors.error,
                                  ),
                                ),
                                child: Text(
                                  pkg.isActive
                                      ? 'Aktif'
                                      : 'Nonaktif / Diarsipkan',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                'Slug: ${pkg.slug}',
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          Text(pkg.name, style: theme.textTheme.headlineSmall),
                          const SizedBox(height: WasanaSpacing.xs),
                          Text(
                            CurrencyFormatter.formatRupiah(pkg.price),
                            style: WasanaTypography.priceStyle(
                              context,
                              fontSize: 22,
                              color: WasanaColors.champagneGoldLight,
                            ),
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          Wrap(
                            spacing: WasanaSpacing.xs,
                            runSpacing: WasanaSpacing.xs,
                            children: <Widget>[
                              _DetailMetaChip(
                                icon: Icons.groups_outlined,
                                label: '${pkg.crewCount} Crew',
                              ),
                              _DetailMetaChip(
                                icon: Icons.checklist_rounded,
                                label: '${pkg.features.length} Fasilitas',
                              ),
                              if (pkg.bookingsCount != null)
                                _DetailMetaChip(
                                  icon: Icons.event_note_outlined,
                                  label: '${pkg.bookingsCount} Booking Terkait',
                                ),
                            ],
                          ),
                          if (pkg.description != null &&
                              pkg.description!.trim().isNotEmpty) ...<Widget>[
                            const SizedBox(height: WasanaSpacing.md),
                            Text(
                              pkg.description!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SectionHeader(
                            title: 'Fasilitas Paket',
                            subtitle:
                                '${pkg.features.length} item fasilitas terurut',
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          if (pkg.features.isEmpty)
                            Text(
                              'Belum ada fasilitas yang tercatat.',
                              style: theme.textTheme.bodySmall,
                            )
                          else
                            ...pkg.features.asMap().entries.map((entry) {
                              final number = entry.key + 1;
                              final feature = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: WasanaSpacing.xs,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    SizedBox(
                                      width: 24,
                                      child: Text(
                                        '$number.',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: WasanaColors.champagneGold,
                                            ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        feature.featureName,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.sm),
                    AppCard(
                      backgroundColor: WasanaColors.adminSurfaceElevated,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: WasanaColors.champagneGold,
                          ),
                          const SizedBox(width: WasanaSpacing.xs),
                          Expanded(
                            child: Text(
                              'Perubahan harga, fasilitas, atau pengarsipan paket '
                              'tidak memengaruhi snapshot harga dan fasilitas '
                              'pada booking lama yang sudah dibuat customer.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.lg),
                    PrimaryButton(
                      label: 'Edit Paket',
                      icon: Icons.edit_outlined,
                      onPressed: () =>
                          context.push(AppRoutes.adminPackageEditPath(pkg.id)),
                    ),
                    if (pkg.isActive) ...<Widget>[
                      const SizedBox(height: WasanaSpacing.sm),
                      OutlineButton(
                        label: 'Nonaktifkan / Arsipkan Paket',
                        icon: Icons.archive_outlined,
                        isLoading: _isArchiving,
                        onPressed: _isArchiving
                            ? null
                            : () => _confirmArchive(pkg),
                      ),
                    ],
                    const SizedBox(height: WasanaSpacing.md),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DetailImagePlaceholder extends StatelessWidget {
  const _DetailImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: WasanaColors.adminSurfaceElevated),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.diamond_outlined,
              size: 40,
              color: WasanaColors.champagneGold,
            ),
            const SizedBox(height: 8),
            Text(
              'Belum Ada Foto Paket',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailMetaChip extends StatelessWidget {
  const _DetailMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WasanaSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: WasanaColors.adminSurfaceElevated,
        borderRadius: WasanaRadii.badgeRadius,
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: WasanaColors.champagneGold),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}
