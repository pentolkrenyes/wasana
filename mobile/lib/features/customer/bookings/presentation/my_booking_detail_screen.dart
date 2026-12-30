import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/navigation_back_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import '../../home/presentation/public_content_providers.dart';
import 'booking_providers.dart';

/// Halaman detail booking & timeline progres khusus customer pemilik (`GET /api/v1/my-bookings/{id}`).
class MyBookingDetailScreen extends ConsumerWidget {
  const MyBookingDetailScreen({required this.bookingId, super.key});

  final String bookingId;

  Future<void> _askViaWhatsApp(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) async {
    final settings = ref.read(publicSettingsProvider).asData?.value;
    final launched = await ref
        .read(whatsappLauncherProvider)
        .openChat(
          phoneNumber: settings?.whatsappNumber,
          message: WhatsAppLauncher.bookingStatusInquiryMessage(
            bookingCode: booking.bookingCode,
            statusLabel: booking.statusLabel ?? booking.status.label,
          ),
        );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat membuka aplikasi WhatsApp di perangkat ini.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parsedId = int.tryParse(bookingId);
    if (parsedId == null || parsedId <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Booking')),
        body: SafeArea(
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Booking Tidak Ditemukan',
            message: 'Data booking yang Anda cari tidak ditemukan.',
            actionLabel: 'Kembali ke Booking Saya',
            onAction: () => navigateBackOrFallback(
              context,
              fallbackRoute: AppRoutes.myBookings,
            ),
          ),
        ),
      );
    }

    final detailAsync = ref.watch(myBookingDetailProvider(parsedId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Booking')),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: () async {
            ref.invalidate(myBookingDetailProvider(parsedId));
            await ref.read(myBookingDetailProvider(parsedId).future);
          },
          child: detailAsync.when(
            loading: () =>
                const LoadingWidget(message: 'Memuat detail booking...'),
            error: (error, _) {
              if (error is ApiException && error.statusCode == 404) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: <Widget>[
                    SizedBox(
                      height: 440,
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Booking Tidak Ditemukan',
                        message: 'Booking ini tidak tersedia atau tidak dimiliki oleh akun Anda.',
                        actionLabel: 'Kembali ke Booking Saya',
                        onAction: () => navigateBackOrFallback(
                          context,
                          fallbackRoute: AppRoutes.myBookings,
                        ),
                      ),
                    ),
                  ],
                );
              }

              final msg = error is ApiException
                  ? error.message
                  : 'Gagal memuat detail booking. Silakan coba lagi.';
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: <Widget>[
                  SizedBox(
                    height: 440,
                    child: ErrorState(
                      message: msg,
                      onRetry: () =>
                          ref.invalidate(myBookingDetailProvider(parsedId)),
                    ),
                  ),
                ],
              );
            },
            data: (booking) => _BookingDetailBody(
              booking: booking,
              onInquiryWhatsApp: () => _askViaWhatsApp(context, ref, booking),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingDetailBody extends StatelessWidget {
  const _BookingDetailBody({
    required this.booking,
    required this.onInquiryWhatsApp,
  });

  final BookingModel booking;
  final VoidCallback onInquiryWhatsApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
              AppCard(
                padding: const EdgeInsets.all(WasanaSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'KODE BOOKING',
                                style: theme.textTheme.labelSmall,
                              ),
                              const SizedBox(height: 2),
                              SelectableText(
                                booking.bookingCode,
                                style: theme.textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          status: booking.status,
                          customLabel: booking.statusLabel,
                        ),
                      ],
                    ),
                    const AppDivider(),
                    _InfoRow(
                      label: 'Calon Pengantin',
                      value: booking.coupleName,
                    ),
                    _InfoRow(label: 'Nomor WhatsApp', value: booking.phone),
                    _InfoRow(label: 'Jenis Acara', value: booking.eventType),
                    _InfoRow(
                      label: 'Tanggal Acara',
                      value: DateFormatter.formatApiDate(
                        booking.eventDate,
                        includeWeekday: true,
                      ),
                    ),
                    _InfoRow(
                      label: 'Jam Acara',
                      value: DateFormatter.formatEventTime(booking.eventTime),
                    ),
                    _InfoRow(label: 'Lokasi / Venue', value: booking.venue),
                    _InfoRow(
                      label: 'Alamat Lengkap',
                      value: booking.venueAddress,
                    ),
                    if (booking.notes != null &&
                        booking.notes!.trim().isNotEmpty)
                      _InfoRow(label: 'Catatan Anda', value: booking.notes!),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),
              AppCard(
                padding: const EdgeInsets.all(WasanaSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionHeader(
                      title: 'Snapshot Paket Pilihan',
                      subtitle:
                          'Harga dan fasilitas terkunci saat booking dibuat',
                    ),
                    const AppDivider(),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            booking.packageNameSnapshot,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatRupiah(
                            booking.packagePriceSnapshot,
                          ),
                          style: WasanaTypography.priceStyle(
                            context,
                            fontSize: 18,
                            color: WasanaColors.darkBrown,
                          ),
                        ),
                      ],
                    ),
                    if (booking.packageFeaturesSnapshot.isNotEmpty) ...<Widget>[
                      const SizedBox(height: WasanaSpacing.sm),
                      ...booking.packageFeaturesSnapshot.map(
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
                                  feature,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),
              AppCard(
                padding: const EdgeInsets.all(WasanaSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionHeader(
                      title: 'Timeline Status Pemesanan',
                      subtitle:
                          'Tahapan proses sesuai data aktual backend WASANA',
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    _BookingVisualTimeline(currentStatus: booking.status),
                    if (booking.statusLogs.isNotEmpty) ...<Widget>[
                      const AppDivider(),
                      Text(
                        'Riwayat Aktivitas Status',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: WasanaSpacing.xs),
                      ...booking.statusLogs.map(
                        (log) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: WasanaSpacing.sm,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: WasanaColors.champagneGold,
                                ),
                              ),
                              const SizedBox(width: WasanaSpacing.xs),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      log.newStatusLabel ?? log.newStatus.label,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: theme.colorScheme.onSurface,
                                          ),
                                    ),
                                    if (log.note != null &&
                                        log.note!.trim().isNotEmpty)
                                      Text(
                                        log.note!,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    if (log.createdAt != null)
                                      Text(
                                        DateFormatter.formatTimestampWib(
                                          log.createdAt,
                                        ),
                                        style: theme.textTheme.labelSmall,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.lg),
              OutlineButton(
                label: 'Tanya Admin via WhatsApp',
                icon: Icons.chat_outlined,
                onPressed: onInquiryWhatsApp,
              ),
              const SizedBox(height: WasanaSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingVisualTimeline extends StatelessWidget {
  const _BookingVisualTimeline({required this.currentStatus});

  final BookingStatus currentStatus;

  static const List<({BookingStatus status, String title})> _milestones =
      <({BookingStatus status, String title})>[
        (status: BookingStatus.pending, title: 'Booking Dibuat'),
        (status: BookingStatus.contacted, title: 'Admin Menghubungi'),
        (status: BookingStatus.negotiation, title: 'Konsultasi'),
        (
          status: BookingStatus.waitingConfirmation,
          title: 'Menunggu Konfirmasi',
        ),
        (status: BookingStatus.confirmed, title: 'Dikonfirmasi'),
        (status: BookingStatus.completed, title: 'Selesai'),
      ];

  int _statusProgressIndex(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 0;
      case BookingStatus.contacted:
        return 1;
      case BookingStatus.negotiation:
        return 2;
      case BookingStatus.waitingConfirmation:
        return 3;
      case BookingStatus.confirmed:
        return 4;
      case BookingStatus.completed:
        return 5;
      case BookingStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCancelled = currentStatus == BookingStatus.cancelled;
    final activeIndex = _statusProgressIndex(currentStatus);

    return Column(
      children: <Widget>[
        ...List<Widget>.generate(_milestones.length, (index) {
          final milestone = _milestones[index];
          final isReached = !isCancelled && index <= activeIndex;
          final isCurrent = !isCancelled && index == activeIndex;
          final isLast = index == _milestones.length - 1 && !isCancelled;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Column(
                children: <Widget>[
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isReached
                          ? WasanaColors.champagneGold
                          : WasanaColors.whiteSurface,
                      border: Border.all(
                        color: isReached
                            ? WasanaColors.champagneGold
                            : WasanaColors.borderSubtle,
                        width: isCurrent ? 2.2 : 1.5,
                      ),
                    ),
                    child: isReached
                        ? const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: WasanaColors.whiteSurface,
                          )
                        : null,
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 22,
                      color: !isCancelled && index < activeIndex
                          ? WasanaColors.champagneGold
                          : WasanaColors.borderSubtle,
                    ),
                ],
              ),
              const SizedBox(width: WasanaSpacing.sm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    milestone.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: isReached
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
        if (isCancelled)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: WasanaColors.error,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: WasanaColors.whiteSurface,
                ),
              ),
              const SizedBox(width: WasanaSpacing.sm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Booking Dibatalkan',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: WasanaColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 118,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          const SizedBox(width: WasanaSpacing.xs),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
