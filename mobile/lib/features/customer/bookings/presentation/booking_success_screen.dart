import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../home/presentation/public_content_providers.dart';
import 'booking_providers.dart';

/// Halaman konfirmasi sukses setelah backend mencatat booking (`201` / replay `200`).
class BookingSuccessScreen extends ConsumerWidget {
  const BookingSuccessScreen({super.key});

  Future<void> _openWhatsApp(
    BuildContext context,
    WidgetRef ref, {
    required String bookingCode,
    required String packageName,
    required String eventDateLabel,
  }) async {
    final settings = ref.read(publicSettingsProvider).asData?.value;
    final launched = await ref
        .read(whatsappLauncherProvider)
        .openChat(
          phoneNumber: settings?.whatsappNumber,
          message: WhatsAppLauncher.bookingCreatedMessage(
            bookingCode: bookingCode,
            packageName: packageName,
            eventDateLabel: eventDateLabel,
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
    final booking = ref.watch(bookingSubmissionProvider).submittedBooking;
    final theme = Theme.of(context);

    void goToMyBookings({required bool clearDraft}) {
      if (clearDraft) {
        ref.read(bookingSubmissionProvider.notifier).clearDraft();
      }
      context.go(AppRoutes.myBookings);
    }

    if (booking == null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            goToMyBookings(clearDraft: false);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Status Booking'),
            leading: IconButton(
              tooltip: 'Kembali ke Booking Saya',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => goToMyBookings(clearDraft: false),
            ),
          ),
          body: SafeArea(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Data Booking Terbaru Tidak Tersedia',
              message: 'Silakan periksa daftar Booking Saya untuk melihat seluruh pengajuan Anda.',
              actionLabel: 'Lihat Booking Saya',
              onAction: () => goToMyBookings(clearDraft: false),
            ),
          ),
        ),
      );
    }

    final formattedDate = DateFormatter.formatApiDate(
      booking.eventDate,
      includeWeekday: true,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          goToMyBookings(clearDraft: true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Booking Terkirim'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(WasanaSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: WasanaSpacing.maxCompactWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      padding: const EdgeInsets.all(WasanaSpacing.lg),
                      child: Column(
                        children: <Widget>[
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: WasanaColors.successSoft,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: WasanaColors.success.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 34,
                              color: WasanaColors.success,
                            ),
                          ),
                          const SizedBox(height: WasanaSpacing.md),
                          Text(
                            'Booking Berhasil Dikirim',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: WasanaSpacing.xs),
                          StatusBadge(
                            status: booking.status,
                            customLabel: booking.statusLabel,
                          ),
                          const SizedBox(height: WasanaSpacing.md),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(WasanaSpacing.md),
                            decoration: BoxDecoration(
                              color: WasanaColors.champagneGoldSoft,
                              borderRadius: WasanaRadii.inputRadius,
                              border: Border.all(
                                color: WasanaColors.champagneGold.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Column(
                              children: <Widget>[
                                Text(
                                  'KODE BOOKING',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: WasanaColors.darkBrown,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SelectableText(
                                  booking.bookingCode,
                                  textAlign: TextAlign.center,
                                  style: WasanaTypography.priceStyle(
                                    context,
                                    fontSize: 20,
                                    color: WasanaColors.primaryBlack,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: WasanaSpacing.md),
                          Text(
                            'Permintaan Anda telah tercatat di sistem WASANA. Tim '
                            'admin kami akan memeriksa ketersediaan tanggal acara '
                            'dan segera menghubungi Anda melalui WhatsApp.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                          const AppDivider(),
                          _DetailLine(
                            label: 'Calon Pengantin',
                            value: booking.coupleName,
                          ),
                          _DetailLine(
                            label: 'Paket Pilihan',
                            value: booking.packageNameSnapshot,
                          ),
                          _DetailLine(
                            label: 'Harga Paket',
                            value: CurrencyFormatter.formatRupiah(
                              booking.packagePriceSnapshot,
                            ),
                          ),
                          _DetailLine(
                            label: 'Tanggal Acara',
                            value: formattedDate,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.lg),
                    PrimaryButton(
                      label: 'Lihat Booking Saya',
                      icon: Icons.calendar_today_outlined,
                      onPressed: () => goToMyBookings(clearDraft: true),
                    ),
                    const SizedBox(height: WasanaSpacing.sm),
                    OutlineButton(
                      label: 'Hubungi WASANA melalui WhatsApp',
                      icon: Icons.chat_outlined,
                      onPressed: () => _openWhatsApp(
                        context,
                        ref,
                        bookingCode: booking.bookingCode,
                        packageName: booking.packageNameSnapshot,
                        eventDateLabel: formattedDate,
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.sm),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(bookingSubmissionProvider.notifier)
                            .clearDraft();
                        context.go(AppRoutes.home);
                      },
                      child: Text(
                        'Kembali ke Beranda',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: WasanaColors.darkBrown,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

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
            width: 112,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          const SizedBox(width: WasanaSpacing.xs),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
