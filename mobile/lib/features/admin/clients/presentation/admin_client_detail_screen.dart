import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/admin_client_model.dart';
import '../../../../shared/models/booking_model.dart';
import 'admin_client_providers.dart';

/// Halaman detail klien read-only Admin WASANA (`GET /api/v1/admin/clients/{id}`).
class AdminClientDetailScreen extends ConsumerWidget {
  const AdminClientDetailScreen({required this.clientId, super.key});

  final String clientId;

  Future<void> _contactClientWhatsApp(
    BuildContext context,
    WidgetRef ref,
    AdminClientDetailModel client,
  ) async {
    final launched = await ref
        .read(whatsappLauncherProvider)
        .openChat(
          phoneNumber: client.phone,
          message: WhatsAppLauncher.adminContactClientMessage(client.name),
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

  String _friendlyError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 403) {
        return 'Akses ditolak. Hanya admin yang dapat melihat detail klien.';
      }
      if (error.statusCode == 404) {
        return 'Data klien tidak ditemukan.';
      }
      return error.message;
    }
    return 'Gagal memuat detail klien. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parsedId = int.tryParse(clientId);
    if (parsedId == null || parsedId <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Klien')),
        body: const SafeArea(
          child: EmptyState(
            icon: Icons.person_off_outlined,
            title: 'Klien Tidak Ditemukan',
            message: 'ID klien tidak valid.',
          ),
        ),
      );
    }

    final detailAsync = ref.watch(adminClientDetailProvider(parsedId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Klien'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Segarkan Detail Klien',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.invalidate(adminClientDetailProvider(parsedId)),
          ),
        ],
      ),
      body: SafeArea(
        child: detailAsync.when(
          loading: () =>
              const LoadingWidget(message: 'Memuat profil & riwayat klien...'),
          error: (error, _) => ErrorState(
            message: _friendlyError(error),
            onRetry: () => ref.invalidate(adminClientDetailProvider(parsedId)),
          ),
          data: (client) {
            final theme = Theme.of(context);
            return RefreshIndicator(
              color: WasanaColors.champagneGold,
              onRefresh: () async {
                ref.invalidate(adminClientDetailProvider(parsedId));
                await ref.read(adminClientDetailProvider(parsedId).future);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(WasanaSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ProfileAvatar(name: client.name, radius: 28),
                              const SizedBox(width: WasanaSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      client.name,
                                      style: theme.textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Role: Customer',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: WasanaColors.champagneGold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const AppDivider(),
                          _ClientInfoRow(
                            icon: Icons.chat_outlined,
                            label: 'Nomor WhatsApp',
                            value: client.phone,
                          ),
                          _ClientInfoRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value:
                                (client.email != null &&
                                    client.email!.trim().isNotEmpty)
                                ? client.email!
                                : 'Belum dicantumkan',
                          ),
                          _ClientInfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Tanggal Bergabung',
                            value: DateFormatter.formatTimestampWib(
                              client.registeredAt,
                            ),
                          ),
                          _ClientInfoRow(
                            icon: Icons.event_note_outlined,
                            label: 'Total Booking',
                            value: '${client.totalBookings} booking',
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          PrimaryButton(
                            label: 'Hubungi via WhatsApp',
                            icon: Icons.chat_rounded,
                            onPressed: () =>
                                _contactClientWhatsApp(context, ref, client),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SectionHeader(
                            title: 'Ringkasan Status Booking',
                            subtitle: 'Distribusi riwayat booking klien ini',
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          if (client.statusSummary.isEmpty)
                            Text(
                              'Belum ada ringkasan status booking.',
                              style: theme.textTheme.bodySmall,
                            )
                          else
                            Wrap(
                              spacing: WasanaSpacing.xs,
                              runSpacing: WasanaSpacing.xs,
                              children: client.statusSummary
                                  .map(
                                    (entry) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: WasanaSpacing.sm,
                                        vertical: WasanaSpacing.xs,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            WasanaColors.adminSurfaceElevated,
                                        borderRadius: WasanaRadii.badgeRadius,
                                        border: Border.all(
                                          color: theme.colorScheme.outline,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          StatusBadge(
                                            status: entry.status,
                                            customLabel: entry.label,
                                            compact: true,
                                          ),
                                          const SizedBox(
                                            width: WasanaSpacing.xs,
                                          ),
                                          Text(
                                            '${entry.count}',
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  color: WasanaColors
                                                      .champagneGoldLight,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SectionHeader(
                            title: 'Riwayat Booking Klien',
                            subtitle: 'Ketuk booking untuk membuka detail dan mengelola status',
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          if (client.bookings.isEmpty)
                            Text(
                              'Klien ini belum pernah mengajukan booking.',
                              style: theme.textTheme.bodySmall,
                            )
                          else
                            ...client.bookings.map(
                              (booking) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: WasanaSpacing.xs,
                                ),
                                child: _ClientBookingHistoryTile(
                                  booking: booking,
                                  onTap: () => context.push(
                                    AppRoutes.adminBookingDetailPath(
                                      booking.id,
                                    ),
                                  ),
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
            );
          },
        ),
      ),
    );
  }
}

class _ClientInfoRow extends StatelessWidget {
  const _ClientInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: WasanaColors.champagneGold),
          const SizedBox(width: WasanaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: theme.textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClientBookingHistoryTile extends StatelessWidget {
  const _ClientBookingHistoryTile({required this.booking, required this.onTap});

  final BookingModel booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      backgroundColor: WasanaColors.adminSurfaceElevated,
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
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: WasanaColors.champagneGoldLight,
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
          const SizedBox(height: 4),
          Text(booking.coupleName, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            '${booking.packageNameSnapshot} • '
            '${CurrencyFormatter.formatRupiah(booking.packagePriceSnapshot)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${DateFormatter.formatApiDate(booking.eventDate)} • '
                  '${DateFormatter.formatEventTime(booking.eventTime)}',
                  style: theme.textTheme.labelSmall,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: WasanaColors.champagneGold,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
