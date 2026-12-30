import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/navigation_back_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import 'booking_providers.dart';

/// Halaman ringkasan & konfirmasi akhir sebelum booking dikirim ke backend.
class BookingSummaryScreen extends ConsumerWidget {
  const BookingSummaryScreen({super.key});

  Future<void> _confirmAndSubmit(BuildContext context, WidgetRef ref) async {
    final submission = ref.read(bookingSubmissionProvider);
    if (submission.isSubmitting || submission.draft == null) {
      return;
    }

    final confirmed = await showWasanaConfirmationDialog(
      context: context,
      title: 'Konfirmasi Pengiriman Booking',
      message:
          'Pastikan seluruh informasi pemesanan sudah benar sebelum mengirim '
          'permintaan booking kepada WASANA.',
      confirmLabel: 'Ya, Kirim',
      cancelLabel: 'Periksa Lagi',
    );

    if (!confirmed || !context.mounted) {
      return;
    }

    final result = await ref.read(bookingSubmissionProvider.notifier).submit();
    if (!context.mounted) {
      return;
    }

    if (result != null) {
      context.go(AppRoutes.bookingSuccess);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookingSubmissionProvider);
    final draft = state.draft;
    final theme = Theme.of(context);

    if (draft == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ringkasan Booking')),
        body: SafeArea(
          child: EmptyState(
            icon: Icons.assignment_outlined,
            title: 'Data Ringkasan Belum Tersedia',
            message: 'Silakan lengkapi formulir pemesanan terlebih dahulu sebelum meninjau ringkasan.',
            actionLabel: 'Isi Form Booking',
            onAction: () => navigateBackOrFallback(
              context,
              fallbackRoute: AppRoutes.bookingCreate,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Ringkasan Booking')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(WasanaSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: WasanaSpacing.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (state.errorMessage != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(WasanaSpacing.md),
                      decoration: BoxDecoration(
                        color: WasanaColors.errorSoft,
                        borderRadius: WasanaRadii.inputRadius,
                        border: Border.all(
                          color: WasanaColors.error.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: WasanaColors.error,
                          ),
                          const SizedBox(width: WasanaSpacing.xs),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: WasanaColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                  ],
                  AppCard(
                    padding: const EdgeInsets.all(WasanaSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SectionHeader(
                          title: 'Periksa Detail Pemesanan',
                          subtitle: 'Status awal booking adalah Menunggu Diproses hingga dikonfirmasi admin WASANA.',
                        ),
                        const AppDivider(),
                        _SummaryItem(
                          label: 'Calon Pengantin',
                          value: draft.coupleName,
                        ),
                        _SummaryItem(
                          label: 'Nomor WhatsApp',
                          value: draft.phone,
                        ),
                        _SummaryItem(
                          label: 'Jenis Acara',
                          value: draft.eventType,
                        ),
                        _SummaryItem(
                          label: 'Tanggal Acara',
                          value: DateFormatter.formatApiDate(
                            draft.eventDate,
                            includeWeekday: true,
                          ),
                        ),
                        _SummaryItem(
                          label: 'Jam Acara',
                          value: DateFormatter.formatEventTime(draft.eventTime),
                        ),
                        _SummaryItem(
                          label: 'Lokasi / Venue',
                          value: draft.venue,
                        ),
                        _SummaryItem(
                          label: 'Alamat Lengkap',
                          value: draft.venueAddress,
                        ),
                        if (draft.notes != null &&
                            draft.notes!.trim().isNotEmpty)
                          _SummaryItem(
                            label: 'Catatan Tambahan',
                            value: draft.notes!,
                          ),
                        const AppDivider(),
                        Text(
                          'Paket Pilihan',
                          style: theme.textTheme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                '${draft.packageItem.name} (${draft.packageItem.crewCount} Crew)',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatRupiah(
                                draft.packageItem.price,
                              ),
                              style: WasanaTypography.priceStyle(
                                context,
                                fontSize: 17,
                                color: WasanaColors.darkBrown,
                              ),
                            ),
                          ],
                        ),
                        if (draft.packageItem.features.isNotEmpty) ...<Widget>[
                          const SizedBox(height: WasanaSpacing.sm),
                          Text(
                            'Fasilitas Paket:',
                            style: theme.textTheme.labelSmall,
                          ),
                          const SizedBox(height: 6),
                          ...draft.packageItem.features.map(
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
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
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
                  const SizedBox(height: WasanaSpacing.lg),
                  PrimaryButton(
                    label: 'Konfirmasi Booking',
                    icon: Icons.send_rounded,
                    isLoading: state.isSubmitting,
                    onPressed: state.isSubmitting
                        ? null
                        : () => _confirmAndSubmit(context, ref),
                  ),
                  const SizedBox(height: WasanaSpacing.sm),
                  OutlineButton(
                    label: 'Ubah Data',
                    icon: Icons.edit_outlined,
                    onPressed: state.isSubmitting ? null : () => context.pop(),
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: WasanaSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: theme.textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
