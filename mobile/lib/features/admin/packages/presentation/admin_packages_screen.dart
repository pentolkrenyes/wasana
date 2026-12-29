import 'dart:async';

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

/// Layar daftar & manajemen paket Admin WASANA (`GET /api/v1/admin/packages`).
class AdminPackagesScreen extends ConsumerStatefulWidget {
  const AdminPackagesScreen({super.key});

  @override
  ConsumerState<AdminPackagesScreen> createState() =>
      _AdminPackagesScreenState();
}

class _AdminPackagesScreenState extends ConsumerState<AdminPackagesScreen> {
  final _searchController = TextEditingController();
  Timer? _debounceTimer;
  int? _archivingPackageId;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        ref.read(adminPackagesProvider.notifier).applyFilters(search: value);
      }
    });
  }

  Future<void> _confirmArchivePackage(PackageModel pkg) async {
    final confirmed = await showWasanaConfirmationDialog(
      context: context,
      title: 'Nonaktifkan / Arsipkan Paket',
      message:
          'Paket "${pkg.name}" akan dinonaktifkan dan tidak lagi muncul di '
          'halaman pemesanan customer. Snapshot paket dan harga pada booking '
          'lama tetap terjaga.',
      confirmLabel: 'Ya, Nonaktifkan',
      isDestructive: true,
    );

    if (!confirmed || !mounted) {
      return;
    }

    setState(() => _archivingPackageId = pkg.id);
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
        setState(() => _archivingPackageId = null);
      }
    }
  }

  String _friendlyError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 403) {
        return 'Akses ditolak. Hanya admin yang dapat mengelola paket.';
      }
      return error.message;
    }
    return 'Gagal memuat daftar paket. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final packagesAsync = ref.watch(adminPackagesProvider);
    final currentState = packagesAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Paket'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Muat Ulang Paket',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(adminPackagesProvider.notifier).refresh(),
          ),
          if (currentState?.hasActiveFilters == true)
            IconButton(
              tooltip: 'Reset Filter',
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                _searchController.clear();
                setState(() {});
                ref.read(adminPackagesProvider.notifier).resetFilters();
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.adminPackageCreate),
        backgroundColor: WasanaColors.champagneGold,
        foregroundColor: WasanaColors.primaryBlack,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Paket'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WasanaSpacing.md,
                WasanaSpacing.sm,
                WasanaSpacing.md,
                WasanaSpacing.xs,
              ),
              child: AppTextField(
                controller: _searchController,
                hintText: 'Cari nama atau slug paket...',
                prefixIcon: Icons.search_rounded,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                onFieldSubmitted: (value) {
                  _debounceTimer?.cancel();
                  ref
                      .read(adminPackagesProvider.notifier)
                      .applyFilters(search: value);
                },
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus Pencarian',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          ref
                              .read(adminPackagesProvider.notifier)
                              .applyFilters(search: '');
                        },
                      )
                    : null,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: WasanaSpacing.md,
                vertical: WasanaSpacing.xxs,
              ),
              child: Row(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: WasanaSpacing.xs),
                    child: ChoiceChip(
                      label: const Text('Semua'),
                      selected: currentState?.activeFilter == null,
                      onSelected: (_) => ref
                          .read(adminPackagesProvider.notifier)
                          .applyFilters(clearActiveFilter: true),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: WasanaSpacing.xs),
                    child: ChoiceChip(
                      label: const Text('Aktif'),
                      selected: currentState?.activeFilter == true,
                      onSelected: (_) => ref
                          .read(adminPackagesProvider.notifier)
                          .applyFilters(activeFilter: true),
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Nonaktif'),
                    selected: currentState?.activeFilter == false,
                    onSelected: (_) => ref
                        .read(adminPackagesProvider.notifier)
                        .applyFilters(activeFilter: false),
                  ),
                ],
              ),
            ),
            Expanded(
              child: packagesAsync.when(
                loading: () =>
                    const LoadingWidget(message: 'Memuat daftar paket...'),
                error: (error, _) => ErrorState(
                  message: _friendlyError(error),
                  onRetry: () =>
                      ref.read(adminPackagesProvider.notifier).refresh(),
                ),
                data: (data) {
                  if (data.items.isEmpty) {
                    return EmptyState(
                      icon: Icons.diamond_outlined,
                      title: data.hasActiveFilters
                          ? 'Paket Tidak Ditemukan'
                          : 'Belum Ada Paket Layanan',
                      message: data.hasActiveFilters
                          ? 'Tidak ada paket yang sesuai dengan pencarian atau filter aktif.'
                          : 'Tambahkan paket wedding pertama untuk mulai menerima booking.',
                      actionLabel: data.hasActiveFilters
                          ? 'Reset Filter'
                          : 'Tambah Paket',
                      onAction: data.hasActiveFilters
                          ? () {
                              _searchController.clear();
                              setState(() {});
                              ref
                                  .read(adminPackagesProvider.notifier)
                                  .resetFilters();
                            }
                          : () => context.push(AppRoutes.adminPackageCreate),
                    );
                  }

                  return RefreshIndicator(
                    color: WasanaColors.champagneGold,
                    onRefresh: () =>
                        ref.read(adminPackagesProvider.notifier).refresh(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        WasanaSpacing.md,
                        WasanaSpacing.sm,
                        WasanaSpacing.md,
                        92,
                      ),
                      itemCount: data.items.length + 1,
                      itemBuilder: (context, index) {
                        if (index == data.items.length) {
                          return _PackageListFooter(
                            state: data,
                            onLoadMore: () => ref
                                .read(adminPackagesProvider.notifier)
                                .loadMore(),
                          );
                        }

                        final pkg = data.items[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: WasanaSpacing.sm,
                          ),
                          child: _AdminPackageCard(
                            packageItem: pkg,
                            isArchiving: _archivingPackageId == pkg.id,
                            onTapDetail: () => context.push(
                              AppRoutes.adminPackageDetailPath(pkg.id),
                            ),
                            onTapEdit: () => context.push(
                              AppRoutes.adminPackageEditPath(pkg.id),
                            ),
                            onTapArchive: pkg.isActive
                                ? () => _confirmArchivePackage(pkg)
                                : null,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminPackageCard extends StatelessWidget {
  const _AdminPackageCard({
    required this.packageItem,
    required this.isArchiving,
    required this.onTapDetail,
    required this.onTapEdit,
    this.onTapArchive,
  });

  final PackageModel packageItem;
  final bool isArchiving;
  final VoidCallback onTapDetail;
  final VoidCallback onTapEdit;
  final VoidCallback? onTapArchive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage =
        packageItem.imageUrl != null &&
        packageItem.imageUrl!.trim().isNotEmpty &&
        !packageItem.isPlaceholderImage;

    return AppCard(
      onTap: onTapDetail,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 150,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (hasImage)
                  Image.network(
                    packageItem.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _PackageImagePlaceholder(),
                  )
                else
                  const _PackageImagePlaceholder(),
                Positioned(
                  top: WasanaSpacing.sm,
                  left: WasanaSpacing.sm,
                  child: _ActiveStatusChip(isActive: packageItem.isActive),
                ),
                if (!hasImage)
                  Positioned(
                    bottom: WasanaSpacing.xs,
                    right: WasanaSpacing.xs,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WasanaSpacing.xs,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: WasanaColors.primaryBlack.withValues(
                          alpha: 0.72,
                        ),
                        borderRadius: WasanaRadii.badgeRadius,
                      ),
                      child: Text(
                        'Placeholder',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: WasanaColors.adminTextPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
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
                    Text(
                      CurrencyFormatter.formatRupiah(packageItem.price),
                      style: WasanaTypography.priceStyle(
                        context,
                        fontSize: 16,
                        color: WasanaColors.champagneGoldLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: WasanaSpacing.xs),
                Wrap(
                  spacing: WasanaSpacing.xs,
                  runSpacing: WasanaSpacing.xxs,
                  children: <Widget>[
                    _InfoPill(
                      icon: Icons.groups_outlined,
                      label: '${packageItem.crewCount} Crew',
                    ),
                    _InfoPill(
                      icon: Icons.checklist_rounded,
                      label: '${packageItem.features.length} Fasilitas',
                    ),
                    if (packageItem.bookingsCount != null)
                      _InfoPill(
                        icon: Icons.event_note_outlined,
                        label: '${packageItem.bookingsCount} Booking',
                      ),
                  ],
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
                const SizedBox(height: WasanaSpacing.sm),
                Wrap(
                  spacing: WasanaSpacing.xs,
                  runSpacing: WasanaSpacing.xs,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: onTapDetail,
                      icon: const Icon(Icons.visibility_outlined, size: 17),
                      label: const Text('Detail'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onTapEdit,
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit'),
                    ),
                    if (onTapArchive != null)
                      TextButton.icon(
                        onPressed: isArchiving ? null : onTapArchive,
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                        icon: isArchiving
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.archive_outlined, size: 17),
                        label: const Text('Nonaktifkan'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageImagePlaceholder extends StatelessWidget {
  const _PackageImagePlaceholder();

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
              size: 32,
              color: WasanaColors.champagneGold,
            ),
            const SizedBox(height: 6),
            Text(
              'Foto Paket WASANA',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: WasanaColors.champagneGoldLight),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveStatusChip extends StatelessWidget {
  const _ActiveStatusChip({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final bg = isActive
        ? WasanaColors.success.withValues(alpha: 0.9)
        : WasanaColors.primaryBlack.withValues(alpha: 0.82);
    final border = isActive
        ? WasanaColors.champagneGold
        : WasanaColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WasanaSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: WasanaRadii.badgeRadius,
        border: Border.all(color: border),
      ),
      child: Text(
        isActive ? 'Aktif' : 'Nonaktif',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: WasanaColors.whiteSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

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

class _PackageListFooter extends StatelessWidget {
  const _PackageListFooter({required this.state, required this.onLoadMore});

  final AdminPackagesState state;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: WasanaSpacing.md),
        child: LoadingWidget(compact: true, message: 'Memuat paket...'),
      );
    }

    if (state.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: WasanaSpacing.sm),
        child: Column(
          children: <Widget>[
            Text(
              state.loadMoreError!,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: WasanaSpacing.xs),
            OutlineButton(
              label: 'Coba Muat Lagi',
              fullWidth: false,
              onPressed: onLoadMore,
            ),
          ],
        ),
      );
    }

    if (!state.hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: WasanaSpacing.md),
        child: Text(
          'Menampilkan ${state.items.length} paket',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WasanaSpacing.sm),
      child: OutlineButton(
        label: 'Muat Lebih Banyak',
        icon: Icons.expand_more_rounded,
        onPressed: onLoadMore,
      ),
    );
  }
}
