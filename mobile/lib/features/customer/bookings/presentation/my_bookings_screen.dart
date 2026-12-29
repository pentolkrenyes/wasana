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
import 'booking_providers.dart';

/// Halaman daftar riwayat booking milik customer yang sedang login (`GET /api/v1/my-bookings`).
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  String _friendlyError(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return 'Gagal memuat daftar booking Anda. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Saya'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Buat Booking Baru',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => context.push(AppRoutes.bookingCreate),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: () => ref.read(myBookingsProvider.notifier).refresh(),
          child: bookingsAsync.when(
            loading: () =>
                const LoadingWidget(message: 'Memuat riwayat booking...'),
            error: (error, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                SizedBox(
                  height: 440,
                  child: ErrorState(
                    message: _friendlyError(error),
                    onRetry: () =>
                        ref.read(myBookingsProvider.notifier).refresh(),
                  ),
                ),
              ],
            ),
            data: (state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(
                      WasanaSpacing.md,
                      WasanaSpacing.sm,
                      WasanaSpacing.md,
                      WasanaSpacing.xs,
                    ),
                    child: Row(
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(
                            right: WasanaSpacing.xs,
                          ),
                          child: ChoiceChip(
                            label: const Text('Semua'),
                            selected: state.selectedStatus == null,
                            onSelected: (_) => ref
                                .read(myBookingsProvider.notifier)
                                .filterByStatus(null),
                          ),
                        ),
                        ...BookingStatus.values.map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(
                              right: WasanaSpacing.xs,
                            ),
                            child: ChoiceChip(
                              label: Text(status.label),
                              selected: state.selectedStatus == status,
                              onSelected: (_) => ref
                                  .read(myBookingsProvider.notifier)
                                  .filterByStatus(status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: state.items.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: <Widget>[
                              SizedBox(
                                height: 380,
                                child: EmptyState(
                                  icon: Icons.calendar_today_outlined,
                                  title: state.selectedStatus == null
                                      ? 'Belum Ada Booking'
                                      : 'Tidak Ada Booking',
                                  message: state.selectedStatus == null
                                      ? 'Anda belum pernah mengirim permintaan booking. Pilih paket wedding untuk memulai.'
                                      : 'Belum ada booking dengan status ${state.selectedStatus!.label}.',
                                  actionLabel: state.selectedStatus == null
                                      ? 'Lihat Daftar Paket'
                                      : 'Tampilkan Semua',
                                  onAction: state.selectedStatus == null
                                      ? () => context.go(AppRoutes.packages)
                                      : () => ref
                                            .read(myBookingsProvider.notifier)
                                            .filterByStatus(null),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(WasanaSpacing.md),
                            itemCount:
                                state.items.length + (state.hasMore ? 1 : 0),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: WasanaSpacing.sm),
                            itemBuilder: (context, index) {
                              if (index == state.items.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    top: WasanaSpacing.xs,
                                    bottom: WasanaSpacing.md,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      if (state.loadMoreError != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: WasanaSpacing.xs,
                                          ),
                                          child: Text(
                                            state.loadMoreError!,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: WasanaColors.error,
                                                ),
                                          ),
                                        ),
                                      OutlineButton(
                                        label: 'Muat Lebih Banyak',
                                        isLoading: state.isLoadingMore,
                                        onPressed: () => ref
                                            .read(myBookingsProvider.notifier)
                                            .loadMore(),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final booking = state.items[index];
                              return Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: WasanaSpacing.maxContentWidth,
                                  ),
                                  child: _BookingHistoryCard(
                                    booking: booking,
                                    onTap: () => context.push(
                                      AppRoutes.myBookingDetailPath(booking.id),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BookingHistoryCard extends StatelessWidget {
  const _BookingHistoryCard({required this.booking, required this.onTap});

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
                    color: WasanaColors.darkBrown,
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
          const SizedBox(height: WasanaSpacing.xs),
          Text(booking.coupleName, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Wrap(
            spacing: WasanaSpacing.md,
            runSpacing: 4,
            children: <Widget>[
              _IconMeta(
                icon: Icons.diamond_outlined,
                label: booking.packageNameSnapshot,
              ),
              _IconMeta(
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
                    color: WasanaColors.darkBrown,
                  ),
                ),
              ),
              Text(
                'Diajukan: ${DateFormatter.formatTimestampWib(booking.createdAt)}',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconMeta extends StatelessWidget {
  const _IconMeta({required this.icon, required this.label});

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
