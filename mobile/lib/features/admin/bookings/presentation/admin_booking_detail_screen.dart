import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/booking_model.dart';
import 'admin_booking_providers.dart';
import 'admin_booking_status_dialog.dart';

/// Halaman detail booking admin, catatan internal, log status, & WhatsApp pengantin.
class AdminBookingDetailScreen extends ConsumerWidget {
  const AdminBookingDetailScreen({required this.bookingId, super.key});

  final String bookingId;

  Future<void> _contactCoupleWhatsApp(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) async {
    final launched = await ref
        .read(whatsappLauncherProvider)
        .openChat(
          phoneNumber: booking.phone,
          message: WhatsAppLauncher.adminContactCoupleMessage(
            coupleName: booking.coupleName,
            bookingCode: booking.bookingCode,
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

  Future<void> _openStatusDialog(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) async {
    final updated = await showDialog<BookingModel>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdminBookingStatusDialog(booking: booking),
    );
    if (updated != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status booking ${updated.bookingCode} diperbarui menjadi '
            '${updated.statusLabel ?? updated.status.label}.',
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
        body: const SafeArea(
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Booking Tidak Ditemukan',
            message: 'ID booking tidak valid.',
          ),
        ),
      );
    }

    final detailAsync = ref.watch(adminBookingDetailProvider(parsedId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Booking Admin')),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: () async {
            ref.invalidate(adminBookingDetailProvider(parsedId));
            await ref.read(adminBookingDetailProvider(parsedId).future);
          },
          child: detailAsync.when(
            loading: () =>
                const LoadingWidget(message: 'Memuat detail booking...'),
            error: (error, _) {
              final isNotFound =
                  error is ApiException && error.statusCode == 404;
              if (isNotFound) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const <Widget>[
                    SizedBox(
                      height: 400,
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Booking Tidak Ditemukan',
                        message: 'Data booking tidak ditemukan di server.',
                      ),
                    ),
                  ],
                );
              }
              final msg = error is ApiException
                  ? (error.statusCode == 403
                        ? 'Akses ditolak. Hanya admin yang berhak mengakses detail ini.'
                        : error.message)
                  : 'Gagal memuat detail booking.';
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: <Widget>[
                  SizedBox(
                    height: 400,
                    child: ErrorState(
                      message: msg,
                      onRetry: () =>
                          ref.invalidate(adminBookingDetailProvider(parsedId)),
                    ),
                  ),
                ],
              );
            },
            data: (booking) => _AdminBookingDetailBody(
              booking: booking,
              onContactCouple: () =>
                  _contactCoupleWhatsApp(context, ref, booking),
              onChangeStatus: () => _openStatusDialog(context, ref, booking),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminBookingDetailBody extends StatelessWidget {
  const _AdminBookingDetailBody({
    required this.booking,
    required this.onContactCouple,
    required this.onChangeStatus,
  });

  final BookingModel booking;
  final VoidCallback onContactCouple;
  final VoidCallback onChangeStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canUpdateStatus = !booking.status.isTerminal;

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
              // Header Booking Code & Status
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
                    const SizedBox(height: WasanaSpacing.xs),
                    Text(
                      'Diajukan: ${DateFormatter.formatTimestampWib(booking.createdAt)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    Wrap(
                      spacing: WasanaSpacing.sm,
                      runSpacing: WasanaSpacing.xs,
                      children: <Widget>[
                        PrimaryButton(
                          label: canUpdateStatus
                              ? 'Ubah Status & Catatan Internal'
                              : 'Status Final (${booking.status.label})',
                          icon: Icons.edit_note_rounded,
                          onPressed: canUpdateStatus ? onChangeStatus : null,
                          fullWidth: true,
                        ),
                        OutlineButton(
                          label: 'Hubungi Pengantin',
                          icon: Icons.chat_outlined,
                          onPressed: onContactCouple,
                          fullWidth: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),

              // Informasi Pengantin
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionHeader(title: 'Informasi Pengantin'),
                    const AppDivider(),
                    _DetailFieldRow(
                      label: 'Pengantin Pria',
                      value: booking.groomName,
                    ),
                    _DetailFieldRow(
                      label: 'Pengantin Wanita',
                      value: booking.brideName,
                    ),
                    _DetailFieldRow(
                      label: 'Nomor WhatsApp',
                      value: booking.phone,
                    ),
                    if (booking.customer?.email != null &&
                        booking.customer!.email!.trim().isNotEmpty)
                      _DetailFieldRow(
                        label: 'Email Customer',
                        value: booking.customer!.email!,
                      ),
                    if (booking.customer != null)
                      _DetailFieldRow(
                        label: 'Akun Pemesan',
                        value: booking.customer!.name,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),

              // Informasi Acara
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionHeader(title: 'Informasi Acara'),
                    const AppDivider(),
                    _DetailFieldRow(
                      label: 'Jenis Acara',
                      value: booking.eventType,
                    ),
                    _DetailFieldRow(
                      label: 'Tanggal Acara',
                      value: DateFormatter.formatApiDate(
                        booking.eventDate,
                        includeWeekday: true,
                      ),
                    ),
                    _DetailFieldRow(
                      label: 'Jam Acara',
                      value: DateFormatter.formatEventTime(booking.eventTime),
                    ),
                    _DetailFieldRow(
                      label: 'Lokasi / Venue',
                      value: booking.venue,
                    ),
                    _DetailFieldRow(
                      label: 'Alamat Lengkap',
                      value: booking.venueAddress,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),

              // Informasi Paket Snapshot
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionHeader(
                      title: 'Paket Snapshot',
                      subtitle: 'Menggunakan nama, harga, dan fasilitas yang terkunci saat booking dibuat',
                    ),
                    const AppDivider(),
                    _DetailFieldRow(
                      label: 'Nama Paket',
                      value: booking.packageNameSnapshot,
                    ),
                    _DetailFieldRow(
                      label: 'Harga Snapshot',
                      value: CurrencyFormatter.formatRupiah(
                        booking.packagePriceSnapshot,
                      ),
                    ),
                    if (booking.packageCrewCountSnapshot != null)
                      _DetailFieldRow(
                        label: 'Jumlah Crew Snapshot',
                        value: '${booking.packageCrewCountSnapshot} orang',
                      ),
                    if (booking.packageFeaturesSnapshot.isNotEmpty) ...<Widget>[
                      const SizedBox(height: WasanaSpacing.xs),
                      Text(
                        'Fasilitas Snapshot:',
                        style: theme.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 6),
                      ...booking.packageFeaturesSnapshot.map(
                        (item) => Padding(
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
                                  item,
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

              // Catatan Customer & Catatan Internal Admin
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionHeader(title: 'Catatan & Catatan Internal'),
                    const AppDivider(),
                    _DetailFieldRow(
                      label: 'Catatan Customer',
                      value:
                          (booking.notes != null &&
                              booking.notes!.trim().isNotEmpty)
                          ? booking.notes!
                          : 'Tidak ada catatan dari customer.',
                    ),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: WasanaSpacing.xs),
                      padding: const EdgeInsets.all(WasanaSpacing.sm),
                      decoration: BoxDecoration(
                        color: WasanaColors.adminSurfaceElevated,
                        borderRadius: WasanaRadii.inputRadius,
                        border: Border.all(
                          color: WasanaColors.champagneGold.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 15,
                                color: WasanaColors.champagneGold,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Catatan Internal Admin (Privat)',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: WasanaColors.champagneGoldLight,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            (booking.internalNote != null &&
                                    booking.internalNote!.trim().isNotEmpty)
                                ? booking.internalNote!
                                : 'Belum ada catatan internal.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),

              // Riwayat Perubahan Status
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionHeader(
                      title: 'Riwayat Perubahan Status',
                      subtitle: 'Tercatat otomatis oleh backend',
                    ),
                    const AppDivider(),
                    if (booking.statusLogs.isEmpty)
                      Text(
                        'Belum ada riwayat perubahan status.',
                        style: theme.textTheme.bodySmall,
                      )
                    else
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
                                      log.oldStatusLabel != null
                                          ? '${log.oldStatusLabel} -> ${log.newStatusLabel ?? log.newStatus.label}'
                                          : (log.newStatusLabel ??
                                                log.newStatus.label),
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color:
                                                WasanaColors.champagneGoldLight,
                                          ),
                                    ),
                                    if (log.note != null &&
                                        log.note!.trim().isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                          log.note!,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        '${DateFormatter.formatTimestampWib(log.createdAt)}'
                                        '${log.changedByName != null ? ' • oleh ${log.changedByName}' : ''}',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailFieldRow extends StatelessWidget {
  const _DetailFieldRow({required this.label, required this.value});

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
            width: 124,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          const SizedBox(width: WasanaSpacing.xs),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
