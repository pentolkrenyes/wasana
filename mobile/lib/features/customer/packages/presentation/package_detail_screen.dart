import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/navigation_back_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/package_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../home/presentation/public_content_providers.dart';

/// Halaman detail paket layanan WASANA (`GET /api/v1/packages/{id}`).
class PackageDetailScreen extends ConsumerWidget {
  const PackageDetailScreen({required this.packageId, super.key});

  final String packageId;

  Future<void> _consultWhatsApp(
    BuildContext context,
    WidgetRef ref,
    PackageModel pkg,
  ) async {
    final settings = ref.read(publicSettingsProvider).asData?.value;
    final launched = await ref
        .read(whatsappLauncherProvider)
        .openChat(
          phoneNumber: settings?.whatsappNumber,
          message: WhatsAppLauncher.packageConsultationMessage(pkg.name),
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

  void _startBooking(BuildContext context, WidgetRef ref, PackageModel pkg) {
    final authState = ref.read(authSessionProvider);
    if (!authState.isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    context.push(AppRoutes.bookingCreatePath(packageId: pkg.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parsedId = int.tryParse(packageId);
    if (parsedId == null || parsedId <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Paket')),
        body: const SafeArea(
          child: EmptyState(
            icon: Icons.diamond_outlined,
            title: 'Paket Tidak Tersedia',
            message:
                'Paket yang Anda cari tidak ditemukan atau sudah tidak aktif.',
          ),
        ),
      );
    }

    final detailAsync = ref.watch(packageDetailProvider(parsedId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Paket')),
      body: SafeArea(
        child: detailAsync.when(
          loading: () => const LoadingWidget(message: 'Memuat detail paket...'),
          error: (error, _) {
            final isNotFound = error is ApiException && error.statusCode == 404;
            if (isNotFound) {
              return EmptyState(
                icon: Icons.diamond_outlined,
                title: 'Paket Tidak Tersedia',
                message: 'Paket yang Anda pilih sudah nonaktif atau tidak ditemukan di sistem.',
                actionLabel: 'Lihat Paket Aktif',
                onAction: () => navigateBackOrFallback(
                  context,
                  fallbackRoute: AppRoutes.packages,
                ),
              );
            }
            final message = error is ApiException
                ? error.message
                : 'Gagal memuat detail paket. Silakan coba lagi.';
            return ErrorState(
              message: message,
              onRetry: () => ref.invalidate(packageDetailProvider(parsedId)),
            );
          },
          data: (pkg) {
            if (!pkg.isActive) {
              return EmptyState(
                icon: Icons.diamond_outlined,
                title: 'Paket Tidak Tersedia',
                message: 'Paket ini sedang tidak aktif sehingga tidak dapat dipilih untuk booking baru.',
                actionLabel: 'Lihat Paket Aktif',
                onAction: () => navigateBackOrFallback(
                  context,
                  fallbackRoute: AppRoutes.packages,
                ),
              );
            }

            return _PackageDetailBody(
              pkg: pkg,
              onBookPackage: () => _startBooking(context, ref, pkg),
              onConsultWhatsApp: () => _consultWhatsApp(context, ref, pkg),
            );
          },
        ),
      ),
    );
  }
}

class _PackageDetailBody extends StatelessWidget {
  const _PackageDetailBody({
    required this.pkg,
    required this.onBookPackage,
    required this.onConsultWhatsApp,
  });

  final PackageModel pkg;
  final VoidCallback onBookPackage;
  final VoidCallback onConsultWhatsApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage =
        !pkg.isPlaceholderImage &&
        pkg.imageUrl != null &&
        pkg.imageUrl!.trim().isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: WasanaSpacing.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ClipRRect(
                borderRadius: WasanaRadii.cardRadius,
                child: SizedBox(
                  height: 200,
                  child: hasImage
                      ? Image.network(
                          pkg.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const _DetailCoverFallback(),
                        )
                      : const _DetailCoverFallback(),
                ),
              ),
              const SizedBox(height: WasanaSpacing.md),
              AppCard(
                padding: const EdgeInsets.all(WasanaSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            pkg.name,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(width: WasanaSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: WasanaSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: WasanaColors.champagneGoldSoft,
                            borderRadius: WasanaRadii.badgeRadius,
                            border: Border.all(
                              color: WasanaColors.champagneGold.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.groups_outlined,
                                size: 15,
                                color: WasanaColors.champagneGold,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${pkg.crewCount} Crew',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: WasanaColors.darkBrown,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: WasanaSpacing.xs),
                    Text(
                      CurrencyFormatter.formatRupiah(pkg.price),
                      style: WasanaTypography.priceStyle(
                        context,
                        fontSize: 22,
                        color: WasanaColors.darkBrown,
                      ),
                    ),
                    if (pkg.description != null &&
                        pkg.description!.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: WasanaSpacing.md),
                      Text(pkg.description!, style: theme.textTheme.bodyMedium),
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
                    SectionHeader(
                      title: 'Fasilitas Paket',
                      subtitle:
                          '${pkg.features.length} layanan yang termasuk dalam paket ini',
                    ),
                    const SizedBox(height: WasanaSpacing.sm),
                    if (pkg.features.isEmpty)
                      Text(
                        'Daftar fasilitas belum dicantumkan.',
                        style: theme.textTheme.bodySmall,
                      )
                    else
                      ...pkg.features.map(
                        (feature) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: WasanaColors.champagneGold,
                                ),
                              ),
                              const SizedBox(width: WasanaSpacing.xs),
                              Expanded(
                                child: Text(
                                  feature.featureName,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.lg),
              PrimaryButton(
                label: 'Booking Paket Ini',
                icon: Icons.event_available_outlined,
                onPressed: onBookPackage,
              ),
              const SizedBox(height: WasanaSpacing.sm),
              OutlineButton(
                label: 'Konsultasi via WhatsApp',
                icon: Icons.chat_outlined,
                onPressed: onConsultWhatsApp,
              ),
              const SizedBox(height: WasanaSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailCoverFallback extends StatelessWidget {
  const _DetailCoverFallback();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: WasanaColors.darkBrown),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(WasanaSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.photo_library_outlined,
                size: 36,
                color: WasanaColors.champagneGold,
              ),
              const SizedBox(height: WasanaSpacing.xs),
              Text(
                'Foto Paket Placeholder (Belum Diunggah)',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: WasanaColors.champagneGoldLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
