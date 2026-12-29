import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import 'admin_booking_providers.dart';

/// Layar manajemen daftar booking Admin WASANA (`GET /api/v1/admin/bookings`).
class AdminBookingsScreen extends ConsumerStatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  ConsumerState<AdminBookingsScreen> createState() =>
      _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends ConsumerState<AdminBookingsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        ref.read(adminBookingsProvider.notifier).applyFilters(search: value);
      }
    });
  }

  Future<void> _pickDateRange(AdminBookingsState? currentState) async {
    final nowJakarta = DateFormatter.todayInJakarta();
    final initialRange =
        (currentState?.dateFrom != null && currentState?.dateTo != null)
        ? DateTimeRange(
            start:
                DateFormatter.parseDateOnly(currentState!.dateFrom!) ??
                nowJakarta,
            end:
                DateFormatter.parseDateOnly(currentState.dateTo!) ??
                nowJakarta.add(const Duration(days: 30)),
          )
        : null;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(nowJakarta.year + 6, 12, 31),
      initialDateRange: initialRange,
      helpText: 'Filter Rentang Tanggal Acara',
      cancelText: 'Batal',
      saveText: 'Terapkan',
    );

    if (picked != null && mounted) {
      await ref
          .read(adminBookingsProvider.notifier)
          .applyFilters(
            dateFrom: DateFormatter.toApiDate(picked.start),
            dateTo: DateFormatter.toApiDate(picked.end),
          );
    }
  }

  String _friendlyError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 403) {
        return 'Akses ditolak. Hanya admin yang dapat melihat seluruh booking.';
      }
      return error.message;
    }
    return 'Gagal memuat daftar booking. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(adminBookingsProvider);
    final currentState = bookingsAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Booking'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Filter Tanggal Acara',
            icon: Icon(
              currentState?.dateFrom != null
                  ? Icons.date_range_rounded
                  : Icons.date_range_outlined,
              color: currentState?.dateFrom != null
                  ? WasanaColors.champagneGold
                  : null,
            ),
            onPressed: () => _pickDateRange(currentState),
          ),
          if (currentState?.hasActiveFilters == true)
            IconButton(
              tooltip: 'Reset Filter',
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                _searchController.clear();
                ref.read(adminBookingsProvider.notifier).resetFilters();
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
                hintText: 'Cari kode booking, nama pengantin, atau WhatsApp...',
                prefixIcon: Icons.search_rounded,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                onFieldSubmitted: (value) {
                  _debounceTimer?.cancel();
                  ref
                      .read(adminBookingsProvider.notifier)
                      .applyFilters(search: value);
                },
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus Pencarian',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(adminBookingsProvider.notifier)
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
                      selected: currentState?.selectedStatus == null,
                      onSelected: (_) => ref
                          .read(adminBookingsProvider.notifier)
                          .applyFilters(clearStatus: true),
                    ),
                  ),
                  ...BookingStatus.values.map(
                    (status) => Padding(
                      padding: const EdgeInsets.only(right: WasanaSpacing.xs),
                      child: ChoiceChip(
                        label: Text(status.label),
                        selected: currentState?.selectedStatus == status,
                        onSelected: (_) => ref
                            .read(adminBookingsProvider.notifier)
                            .applyFilters(status: status),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (currentState?.dateFrom != null && currentState?.dateTo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WasanaSpacing.md,
                  WasanaSpacing.xxs,
                  WasanaSpacing.md,
                  0,
                ),
                child: Wrap(
                  children: <Widget>[
                    InputChip(
                      label: Text(
                        '${DateFormatter.formatApiDate(currentState!.dateFrom)} – '
                        '${DateFormatter.formatApiDate(currentState.dateTo)}',
                      ),
                      onDeleted: () => ref
                          .read(adminBookingsProvider.notifier)
                          .applyFilters(clearDates: true),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                color: WasanaColors.champagneGold,
                onRefresh: () =>
                    ref.read(adminBookingsProvider.notifier).refresh(),
                child: bookingsAsync.when(
                  loading: () => const _BookingsSkeleton(),
                  error: (error, _) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: <Widget>[
                      SizedBox(
                        height: 400,
                        child: ErrorState(
                          message: _friendlyError(error),
                          onRetry: () => ref
                              .read(adminBookingsProvider.notifier)
                              .refresh(),
                        ),
                      ),
                    ],
                  ),
                  data: (state) {
                    if (state.items.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: <Widget>[
                          SizedBox(
                            height: 380,
                            child: EmptyState(
                              icon: Icons.event_note_outlined,
                              title: 'Booking Tidak Ditemukan',
                              message: state.hasActiveFilters
                                  ? 'Tidak ada booking yang sesuai dengan pencarian atau filter saat ini.'
                                  : 'Belum ada data booking yang tercatat di sistem.',
                              actionLabel: state.hasActiveFilters
                                  ? 'Reset Filter'
                                  : null,
                              onAction: state.hasActiveFilters
                                  ? () {
                                      _searchController.clear();
                                      ref
                                          .read(adminBookingsProvider.notifier)
                                          .resetFilters();
                                    }
                                  : null,
                            ),
                          ),
                        ],
                      );
                    }

                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(WasanaSpacing.md),
                      itemCount: state.items.length + (state.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: WasanaSpacing.sm),
                      itemBuilder: (context, index) {
                        if (index == state.items.length) {
                          return Column(
                            children: <Widget>[
                              if (state.loadMoreError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: WasanaSpacing.xs,
                                  ),
                                  child: Text(
                                    state.loadMoreError!,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: WasanaColors.error),
                                  ),
                                ),
                              OutlineButton(
                                label: 'Muat Lebih Banyak',
                                isLoading: state.isLoadingMore,
                                onPressed: () => ref
                                    .read(adminBookingsProvider.notifier)
                                    .loadMore(),
                              ),
                            ],
                          );
                        }

                        final booking = state.items[index];
                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: WasanaSpacing.maxContentWidth,
                            ),
                            child: _AdminBookingCard(
                              booking: booking,
                              onTap: () => context.push(
                                AppRoutes.adminBookingDetailPath(booking.id),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminBookingCard extends StatelessWidget {
  const _AdminBookingCard({required this.booking, required this.onTap});

  final BookingModel booking;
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
                  booking.bookingCode,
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
                status: booking.status,
                customLabel: booking.statusLabel,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(booking.coupleName, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Wrap(
            spacing: WasanaSpacing.md,
            runSpacing: 4,
            children: <Widget>[
              _MetaChip(icon: Icons.phone_outlined, label: booking.phone),
              _MetaChip(
                icon: Icons.diamond_outlined,
                label: booking.packageNameSnapshot,
              ),
              _MetaChip(
                icon: Icons.calendar_today_outlined,
                label: DateFormatter.formatApiDate(booking.eventDate),
              ),
            ],
          ),
          const AppDivider(verticalSpacing: WasanaSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  CurrencyFormatter.formatRupiah(booking.packagePriceSnapshot),
                  style: WasanaTypography.priceStyle(
                    context,
                    fontSize: 16,
                    color: WasanaColors.champagneGoldLight,
                  ),
                ),
              ),
              Text(
                'Lihat Detail',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: WasanaColors.champagneGold,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: WasanaColors.champagneGold,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: WasanaColors.champagneGold),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _BookingsSkeleton extends StatelessWidget {
  const _BookingsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: WasanaSpacing.sm),
      itemBuilder: (context, _) => const AppCard(
        child: SizedBox(
          height: 120,
          child: LoadingWidget(
            message: 'Memuat daftar booking...',
            compact: true,
          ),
        ),
      ),
    );
  }
}
