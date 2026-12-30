import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/asset_config.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/admin_dashboard_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../../update/presentation/widgets/update_available_banner.dart';
import 'admin_dashboard_providers.dart';

/// Dashboard eksekutif Admin WASANA terhubung ke `GET /api/v1/admin/dashboard`.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  static final NumberFormat _countFormat = NumberFormat('#,##0', 'id_ID');

  String _formatCount(int value) => _countFormat.format(value);

  String _friendlyError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 403) {
        return 'Akses ditolak. Halaman ini khusus untuk admin WASANA.';
      }
      return error.message;
    }
    return 'Gagal memuat ringkasan dashboard. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).user;
    final dashboardAsync = ref.watch(adminDashboardProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              AssetConfig.roundedIconAssetPath,
              width: 28,
              height: 28,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: WasanaSpacing.xs),
            const WasanaWordmark(
              tone: WasanaWordmarkTone.lightOnDark,
              showMonogram: false,
              showSubtitle: false,
              titleFontSize: 18,
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Segarkan Dashboard',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(adminDashboardProvider.notifier).refresh(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: WasanaSpacing.sm),
            child: GestureDetector(
              onTap: () => context.go(AppRoutes.adminProfile),
              child: ProfileAvatar(name: user?.name ?? 'Admin', radius: 17),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: () => ref.read(adminDashboardProvider.notifier).refresh(),
          child: dashboardAsync.when(
            loading: () => const _DashboardSkeleton(),
            error: (error, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                SizedBox(
                  height: 440,
                  child: ErrorState(
                    icon: error is ApiException && error.statusCode == 403
                        ? Icons.lock_outline_rounded
                        : Icons.wifi_off_rounded,
                    title: error is ApiException && error.statusCode == 403
                        ? 'Akses Ditolak'
                        : 'Gagal Memuat Dashboard',
                    message: _friendlyError(error),
                    onRetry: error is ApiException && error.statusCode == 403
                        ? null
                        : () => ref
                              .read(adminDashboardProvider.notifier)
                              .refresh(),
                  ),
                ),
              ],
            ),
            data: (dashboard) {
              final stats = dashboard.statistics;
              final totalBookings = stats.totalBookings;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(WasanaSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: WasanaSpacing.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const UpdateAvailableBannerSlot(),
                        // A. Header sapaan admin
                        AppCard(
                          onTap: () => context.go(AppRoutes.adminProfile),
                          child: Row(
                            children: <Widget>[
                              ProfileAvatar(
                                name: user?.name ?? 'Admin WASANA',
                                radius: 24,
                              ),
                              const SizedBox(width: WasanaSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Halo, ${user?.name ?? 'Admin WASANA'}',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Ringkasan operasional WASANA (${DateFormatter.formatDate(DateFormatter.todayInJakarta())})',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: WasanaColors.champagneGold,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: WasanaSpacing.lg),

                        // B. Summary Cards Utama + Operasional
                        const SectionHeader(
                          title: 'Ringkasan Utama',
                          subtitle: 'Data agregat langsung dari server WASANA',
                        ),
                        const SizedBox(height: WasanaSpacing.sm),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 560
                                ? 3
                                : (constraints.maxWidth >= 300 ? 2 : 1);
                            final width = columns == 1
                                ? constraints.maxWidth
                                : (constraints.maxWidth -
                                          WasanaSpacing.sm * (columns - 1)) /
                                      columns;

                            final cards = <_KpiSpec>[
                              _KpiSpec(
                                label: 'Total Klien',
                                value: _formatCount(stats.totalClients),
                                icon: Icons.people_outline_rounded,
                              ),
                              _KpiSpec(
                                label: 'Total Booking',
                                value: _formatCount(stats.totalBookings),
                                icon: Icons.event_note_outlined,
                              ),
                              _KpiSpec(
                                label: 'Booking Pending',
                                value: _formatCount(stats.pendingBookings),
                                icon: Icons.hourglass_top_rounded,
                              ),
                              _KpiSpec(
                                label: 'Booking Dikonfirmasi',
                                value: _formatCount(stats.confirmedBookings),
                                icon: Icons.verified_outlined,
                              ),
                              _KpiSpec(
                                label: 'Acara Mendatang',
                                value: _formatCount(stats.upcomingEvents),
                                icon: Icons.event_available_outlined,
                              ),
                              _KpiSpec(
                                label: 'Paket Aktif',
                                value: _formatCount(stats.activePackages),
                                icon: Icons.diamond_outlined,
                              ),
                            ];

                            return Wrap(
                              spacing: WasanaSpacing.sm,
                              runSpacing: WasanaSpacing.sm,
                              children: cards
                                  .map(
                                    (spec) => SizedBox(
                                      width: width,
                                      child: _KpiCard(spec: spec),
                                    ),
                                  )
                                  .toList(growable: false),
                            );
                          },
                        ),
                        const SizedBox(height: WasanaSpacing.xl),

                        // E. Status Overview (7 status eksplisit)
                        const SectionHeader(
                          title: 'Ringkasan Status Booking',
                          subtitle: 'Distribusi seluruh tahap pemesanan aktif & selesai',
                        ),
                        const SizedBox(height: WasanaSpacing.sm),
                        AppCard(
                          child: Column(
                            children: dashboard.statusSummary
                                .map((item) {
                                  final ratio = totalBookings > 0
                                      ? item.count / totalBookings
                                      : 0.0;
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: WasanaSpacing.sm,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Text(
                                                item.label,
                                                style:
                                                    theme.textTheme.bodyMedium,
                                              ),
                                            ),
                                            Text(
                                              _formatCount(item.count),
                                              style:
                                                  WasanaTypography.priceStyle(
                                                    context,
                                                    fontSize: 15,
                                                    color: WasanaColors
                                                        .champagneGoldLight,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius: WasanaRadii.badgeRadius,
                                          child: LinearProgressIndicator(
                                            value: ratio.clamp(0.0, 1.0),
                                            minHeight: 6,
                                            backgroundColor: WasanaColors
                                                .adminSurfaceElevated,
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                  Color
                                                >(WasanaColors.champagneGold),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                })
                                .toList(growable: false),
                          ),
                        ),
                        const SizedBox(height: WasanaSpacing.xl),

                        // C. Booking Terbaru
                        SectionHeader(
                          title: 'Booking Terbaru',
                          subtitle: 'Permintaan pemesanan paling baru',
                          actionLabel: 'Lihat Semua',
                          onAction: () => context.go(AppRoutes.adminBookings),
                        ),
                        const SizedBox(height: WasanaSpacing.sm),
                        if (dashboard.recentBookings.isEmpty)
                          const AppCard(
                            child: EmptyState(
                              icon: Icons.event_note_outlined,
                              title: 'Belum Ada Booking',
                              message: 'Belum ada permintaan booking masuk.',
                            ),
                          )
                        else
                          ...dashboard.recentBookings.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: WasanaSpacing.sm,
                              ),
                              child: _RecentBookingCard(
                                item: item,
                                onTap: () => context.push(
                                  AppRoutes.adminBookingDetailPath(item.id),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: WasanaSpacing.lg),

                        // D. Acara Mendatang
                        const SectionHeader(
                          title: 'Acara Mendatang (Dikonfirmasi)',
                          subtitle: 'Jadwal terdekat zona Asia/Jakarta',
                        ),
                        const SizedBox(height: WasanaSpacing.sm),
                        if (dashboard.upcomingEvents.isEmpty)
                          const AppCard(
                            child: EmptyState(
                              icon: Icons.event_available_outlined,
                              title: 'Belum Ada Acara Mendatang',
                              message: 'Belum ada booking terkonfirmasi untuk tanggal mendatang.',
                            ),
                          )
                        else
                          ...dashboard.upcomingEvents.map(
                            (event) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: WasanaSpacing.sm,
                              ),
                              child: _UpcomingEventCard(
                                event: event,
                                onTap: () => context.push(
                                  AppRoutes.adminBookingDetailPath(event.id),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: WasanaSpacing.md),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _KpiSpec {
  const _KpiSpec({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.spec});

  final _KpiSpec spec;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(WasanaSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(spec.icon, size: 20, color: WasanaColors.champagneGold),
          const SizedBox(height: WasanaSpacing.xs),
          Text(
            spec.value,
            style: WasanaTypography.priceStyle(
              context,
              fontSize: 22,
              color: WasanaColors.champagneGoldLight,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            spec.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RecentBookingCard extends StatelessWidget {
  const _RecentBookingCard({required this.item, required this.onTap});

  final RecentBookingItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  item.bookingCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: WasanaColors.champagneGoldLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: WasanaSpacing.xs),
              StatusBadge(
                status: item.status,
                customLabel: item.statusLabel,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(item.coupleName, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Wrap(
            spacing: WasanaSpacing.md,
            runSpacing: 4,
            children: <Widget>[
              Text(item.packageNameSnapshot, style: theme.textTheme.bodySmall),
              Text(
                DateFormatter.formatApiDate(item.eventDate),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            CurrencyFormatter.formatRupiah(item.packagePriceSnapshot),
            style: WasanaTypography.priceStyle(
              context,
              fontSize: 15,
              color: WasanaColors.champagneGoldLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingEventCard extends StatelessWidget {
  const _UpcomingEventCard({required this.event, required this.onTap});

  final UpcomingEventItem event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: WasanaColors.adminSurfaceElevated,
              borderRadius: BorderRadius.circular(WasanaRadii.md),
              border: Border.all(
                color: WasanaColors.champagneGold.withValues(alpha: 0.45),
              ),
            ),
            child: const Icon(
              Icons.event_available_outlined,
              color: WasanaColors.champagneGold,
            ),
          ),
          const SizedBox(width: WasanaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(event.coupleName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${DateFormatter.formatApiDate(event.eventDate)} • '
                  '${DateFormatter.formatEventTime(event.eventTime)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: WasanaColors.champagneGoldLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${event.venue} • ${event.packageNameSnapshot}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      children: const <Widget>[
        AppCard(child: SizedBox(height: 72)),
        SizedBox(height: WasanaSpacing.md),
        AppCard(child: SizedBox(height: 180)),
        SizedBox(height: WasanaSpacing.md),
        LoadingWidget(message: 'Memuat ringkasan dashboard admin...'),
      ],
    );
  }
}
