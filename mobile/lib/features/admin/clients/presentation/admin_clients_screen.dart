import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/admin_client_model.dart';
import 'admin_client_providers.dart';

/// Layar manajemen daftar calon pengantin/klien read-only Admin WASANA.
class AdminClientsScreen extends ConsumerStatefulWidget {
  const AdminClientsScreen({super.key});

  @override
  ConsumerState<AdminClientsScreen> createState() => _AdminClientsScreenState();
}

class _AdminClientsScreenState extends ConsumerState<AdminClientsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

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
        ref.read(adminClientsProvider.notifier).applyFilters(search: value);
      }
    });
  }

  Future<void> _pickRegistrationDateRange(AdminClientsState? current) async {
    final nowJakarta = DateFormatter.todayInJakarta();
    final initialRange = (current?.dateFrom != null && current?.dateTo != null)
        ? DateTimeRange(
            start:
                DateFormatter.parseDateOnly(current!.dateFrom!) ??
                nowJakarta.subtract(const Duration(days: 30)),
            end: DateFormatter.parseDateOnly(current.dateTo!) ?? nowJakarta,
          )
        : null;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(nowJakarta.year + 1, 12, 31),
      initialDateRange: initialRange,
      helpText: 'Filter Tanggal Registrasi Klien',
      cancelText: 'Batal',
      saveText: 'Terapkan',
    );

    if (picked != null && mounted) {
      await ref
          .read(adminClientsProvider.notifier)
          .applyFilters(
            dateFrom: DateFormatter.toApiDate(picked.start),
            dateTo: DateFormatter.toApiDate(picked.end),
          );
    }
  }

  String _friendlyError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 403) {
        return 'Akses ditolak. Hanya admin yang dapat melihat daftar klien.';
      }
      return error.message;
    }
    return 'Gagal memuat daftar klien. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(adminClientsProvider);
    final currentState = clientsAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Klien'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Filter Tanggal Registrasi',
            icon: Icon(
              currentState?.dateFrom != null
                  ? Icons.date_range_rounded
                  : Icons.date_range_outlined,
              color: currentState?.dateFrom != null
                  ? WasanaColors.champagneGold
                  : null,
            ),
            onPressed: () => _pickRegistrationDateRange(currentState),
          ),
          if (currentState?.hasActiveFilters == true)
            IconButton(
              tooltip: 'Reset Filter',
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                _searchController.clear();
                setState(() {});
                ref.read(adminClientsProvider.notifier).resetFilters();
              },
            ),
        ],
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
                hintText: 'Cari nama, nomor WhatsApp, atau email klien...',
                prefixIcon: Icons.search_rounded,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                onFieldSubmitted: (value) {
                  _debounceTimer?.cancel();
                  ref
                      .read(adminClientsProvider.notifier)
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
                              .read(adminClientsProvider.notifier)
                              .applyFilters(search: '');
                        },
                      )
                    : null,
              ),
            ),
            if (currentState?.dateFrom != null && currentState?.dateTo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WasanaSpacing.md,
                  0,
                  WasanaSpacing.md,
                  WasanaSpacing.xs,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(
                      'Registrasi: ${DateFormatter.formatApiDate(currentState!.dateFrom)} '
                      '- ${DateFormatter.formatApiDate(currentState.dateTo)}',
                    ),
                    onDeleted: () => ref
                        .read(adminClientsProvider.notifier)
                        .applyFilters(clearDates: true),
                  ),
                ),
              ),
            Expanded(
              child: clientsAsync.when(
                loading: () =>
                    const LoadingWidget(message: 'Memuat data klien...'),
                error: (error, _) => ErrorState(
                  message: _friendlyError(error),
                  onRetry: () =>
                      ref.read(adminClientsProvider.notifier).refresh(),
                ),
                data: (data) {
                  if (data.items.isEmpty) {
                    return EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: data.hasActiveFilters
                          ? 'Klien Tidak Ditemukan'
                          : 'Belum Ada Klien Terdaftar',
                      message: data.hasActiveFilters
                          ? 'Tidak ada akun customer yang cocok dengan filter atau pencarian ini.'
                          : 'Customer yang mendaftar di aplikasi WASANA akan tampil di sini.',
                      actionLabel: data.hasActiveFilters
                          ? 'Reset Filter'
                          : null,
                      onAction: data.hasActiveFilters
                          ? () {
                              _searchController.clear();
                              setState(() {});
                              ref
                                  .read(adminClientsProvider.notifier)
                                  .resetFilters();
                            }
                          : null,
                    );
                  }

                  return RefreshIndicator(
                    color: WasanaColors.champagneGold,
                    onRefresh: () =>
                        ref.read(adminClientsProvider.notifier).refresh(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        WasanaSpacing.md,
                        WasanaSpacing.xs,
                        WasanaSpacing.md,
                        WasanaSpacing.lg,
                      ),
                      itemCount: data.items.length + 1,
                      itemBuilder: (context, index) {
                        if (index == data.items.length) {
                          return _ClientsListFooter(
                            state: data,
                            onLoadMore: () => ref
                                .read(adminClientsProvider.notifier)
                                .loadMore(),
                          );
                        }

                        final client = data.items[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: WasanaSpacing.sm,
                          ),
                          child: _AdminClientCard(
                            client: client,
                            onTap: () => context.push(
                              AppRoutes.adminClientDetailPath(client.id),
                            ),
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

class _AdminClientCard extends StatelessWidget {
  const _AdminClientCard({required this.client, required this.onTap});

  final AdminClientModel client;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latest = client.latestBooking;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ProfileAvatar(name: client.name, radius: 22),
              const SizedBox(width: WasanaSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(client.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      client.phone,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: WasanaColors.champagneGoldLight,
                      ),
                    ),
                    if (client.email != null &&
                        client.email!.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        client.email!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: WasanaSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: WasanaSpacing.xs,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: WasanaColors.adminSurfaceElevated,
                  borderRadius: WasanaRadii.badgeRadius,
                  border: Border.all(
                    color: WasanaColors.champagneGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  '${client.totalBookings} Booking',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: WasanaColors.champagneGoldLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: WasanaSpacing.sm),
          Text(
            'Terdaftar: ${DateFormatter.formatTimestampWib(client.registeredAt)}',
            style: theme.textTheme.labelSmall,
          ),
          if (latest != null) ...<Widget>[
            const SizedBox(height: WasanaSpacing.xs),
            Container(
              padding: const EdgeInsets.all(WasanaSpacing.xs),
              decoration: BoxDecoration(
                color: WasanaColors.adminSurfaceElevated,
                borderRadius: WasanaRadii.badgeRadius,
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Terbaru: ${latest.bookingCode} • ${latest.packageNameSnapshot}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          'Acara ${DateFormatter.formatApiDate(latest.eventDate)}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: WasanaSpacing.xs),
                  StatusBadge(
                    status: latest.status,
                    customLabel: latest.statusLabel,
                    compact: true,
                  ),
                ],
              ),
            ),
          ] else ...<Widget>[
            const SizedBox(height: WasanaSpacing.xs),
            Text(
              'Belum memiliki permintaan booking.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _ClientsListFooter extends StatelessWidget {
  const _ClientsListFooter({required this.state, required this.onLoadMore});

  final AdminClientsState state;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: WasanaSpacing.md),
        child: LoadingWidget(compact: true, message: 'Memuat klien...'),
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
          'Menampilkan ${state.items.length} klien',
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
