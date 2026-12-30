import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/asset_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_error_mapper.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/app_settings_model.dart';
import '../../../../shared/models/gallery_item_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../../update/presentation/widgets/update_available_banner.dart';
import '../data/public_content_repository.dart';
import 'public_content_providers.dart';

/// Layar Beranda WASANA untuk calon pengantin & pengunjung publik.
class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  String _friendlyErrorMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return ApiErrorMapper.mapHttpResponse(statusCode: 500, data: null).message;
  }

  Future<void> _openWhatsApp(
    BuildContext context,
    WidgetRef ref,
    String? phoneNumber,
  ) async {
    final launched = await ref
        .read(whatsappLauncherProvider)
        .openChat(
          phoneNumber: phoneNumber,
          message: WhatsAppLauncher.generalConsultationMessage(),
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
    final theme = Theme.of(context);
    final authState = ref.watch(authSessionProvider);
    final homeAsync = ref.watch(homeContentProvider);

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
            Text(
              AppConstants.appName,
              style: theme.textTheme.titleLarge?.copyWith(
                letterSpacing: 3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          if (!authState.isAuthenticated)
            TextButton.icon(
              onPressed: () => context.push(AppRoutes.login),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('Masuk'),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: () => ref.read(homeContentProvider.notifier).refresh(),
          child: homeAsync.when(
            loading: () => const _HomeSkeletonView(),
            error: (error, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                SizedBox(
                  height: 440,
                  child: ErrorState(
                    message: _friendlyErrorMessage(error),
                    onRetry: () =>
                        ref.read(homeContentProvider.notifier).refresh(),
                  ),
                ),
              ],
            ),
            data: (data) => _HomeContentBody(
              data: data,
              customerName: authState.user?.name,
              isAuthenticated: authState.isAuthenticated,
              onConsultWhatsApp: () =>
                  _openWhatsApp(context, ref, data.settings.whatsappNumber),
              onBookPackage: (packageId) {
                if (!authState.isAuthenticated) {
                  context.push(AppRoutes.login);
                  return;
                }
                context.push(AppRoutes.bookingCreatePath(packageId: packageId));
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeContentBody extends StatelessWidget {
  const _HomeContentBody({
    required this.data,
    required this.isAuthenticated,
    required this.onConsultWhatsApp,
    required this.onBookPackage,
    this.customerName,
  });

  final HomeContentData data;
  final String? customerName;
  final bool isAuthenticated;
  final VoidCallback onConsultWhatsApp;
  final void Function(int packageId) onBookPackage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = data.settings;
    final packages = data.packages;
    final galleryItems = data.galleryPreview.items;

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
              Text(
                customerName != null && customerName!.trim().isNotEmpty
                    ? 'Halo, $customerName'
                    : 'Selamat Datang, Calon Pengantin',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: WasanaColors.darkBrown,
                ),
              ),
              const SizedBox(height: WasanaSpacing.xs),
              _HeroBanner(
                settings: settings,
                onExplorePackages: () => context.go(AppRoutes.packages),
                onConsultWhatsApp: onConsultWhatsApp,
              ),
              const SizedBox(height: WasanaSpacing.xl),
              SectionHeader(
                title: 'Tentang & Layanan Kami',
                subtitle: settings.description ?? 'Pendampingan perencanaan hingga hari bahagia Anda dengan koordinasi tim yang tertib, hangat, dan profesional.',
              ),
              const SizedBox(height: WasanaSpacing.sm),
              const _HighlightsGrid(),
              const SizedBox(height: WasanaSpacing.xl),
              SectionHeader(
                title: 'Paket Unggulan',
                subtitle: 'Pilihan paket resmi sesuai ketersediaan sistem',
                actionLabel: 'Lihat Semua',
                onAction: () => context.go(AppRoutes.packages),
              ),
              const SizedBox(height: WasanaSpacing.sm),
              if (packages.isEmpty)
                const AppCard(
                  child: EmptyState(
                    icon: Icons.diamond_outlined,
                    title: 'Belum Ada Paket Aktif',
                    message: 'Paket layanan saat ini belum tersedia. Hubungi admin WASANA untuk informasi terbaru.',
                  ),
                )
              else
                ...packages
                    .take(3)
                    .map(
                      (pkg) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: WasanaSpacing.md,
                        ),
                        child: PackageCard(
                          packageItem: pkg,
                          onTap: () =>
                              context.push(AppRoutes.packageDetailPath(pkg.id)),
                          onViewDetail: () =>
                              context.push(AppRoutes.packageDetailPath(pkg.id)),
                          onBook: () => onBookPackage(pkg.id),
                        ),
                      ),
                    ),
              const SizedBox(height: WasanaSpacing.lg),
              SectionHeader(
                title: 'Galeri Momen',
                subtitle: 'Dokumentasi acara dan pratinjau konsep pernikahan',
                actionLabel: 'Lihat Semua',
                onAction: () => context.push(AppRoutes.gallery),
              ),
              const SizedBox(height: WasanaSpacing.sm),
              if (galleryItems.isEmpty)
                const AppCard(
                  child: EmptyState(
                    icon: Icons.photo_library_outlined,
                    title: 'Galeri Belum Tersedia',
                    message: 'Dokumentasi acara akan segera hadir.',
                  ),
                )
              else
                SizedBox(
                  height: 184,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: galleryItems.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: WasanaSpacing.sm),
                    itemBuilder: (context, index) => _GalleryPreviewTile(
                      item: galleryItems[index],
                      onTap: () => context.push(AppRoutes.gallery),
                    ),
                  ),
                ),
              const SizedBox(height: WasanaSpacing.xl),
              AppCard(
                backgroundColor: WasanaColors.champagneGoldSoft,
                borderColor: WasanaColors.champagneGold.withValues(alpha: 0.6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Siap Diskusikan Hari Bahagia Anda?',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: WasanaSpacing.xxs),
                    Text(
                      isAuthenticated
                          ? 'Ajukan booking dari halaman paket atau konsultasikan kebutuhan acara Anda bersama tim WASANA.'
                          : 'Konsultasikan konsep acara Anda melalui WhatsApp atau masuk akun untuk mengajukan booking.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: WasanaColors.darkBrown,
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    PrimaryButton(
                      label: 'Konsultasi via WhatsApp',
                      icon: Icons.chat_outlined,
                      onPressed: onConsultWhatsApp,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: WasanaSpacing.lg),
              _ContactFooter(settings: settings),
              const SizedBox(height: WasanaSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.settings,
    required this.onExplorePackages,
    required this.onConsultWhatsApp,
  });

  final AppSettingsModel settings;
  final VoidCallback onExplorePackages;
  final VoidCallback onConsultWhatsApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(WasanaSpacing.lg),
      decoration: BoxDecoration(
        color: WasanaColors.primaryBlack,
        borderRadius: WasanaRadii.cardRadius,
        border: Border.all(
          color: WasanaColors.champagneGold.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!settings.isLogoPlaceholder &&
              settings.logoUrl != null &&
              settings.logoUrl!.trim().isNotEmpty) ...<Widget>[
            ClipRRect(
              borderRadius: WasanaRadii.inputRadius,
              child: Image.network(
                settings.logoUrl!,
                height: 44,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const WasanaWordmark(
                  tone: WasanaWordmarkTone.lightOnDark,
                  showMonogram: false,
                  titleFontSize: 22,
                ),
              ),
            ),
            const SizedBox(height: WasanaSpacing.sm),
          ] else
            Text(
              settings.businessName.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: WasanaColors.champagneGold,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: WasanaSpacing.xs),
          Text(
            settings.tagline,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: WasanaColors.ivoryBackground,
            ),
          ),
          const SizedBox(height: WasanaSpacing.md),
          Wrap(
            spacing: WasanaSpacing.sm,
            runSpacing: WasanaSpacing.xs,
            children: <Widget>[
              ElevatedButton.icon(
                onPressed: onExplorePackages,
                style: ElevatedButton.styleFrom(
                  backgroundColor: WasanaColors.champagneGold,
                  foregroundColor: WasanaColors.primaryBlack,
                  minimumSize: const Size(0, 44),
                ),
                icon: const Icon(Icons.diamond_outlined, size: 18),
                label: const Text('Lihat Paket'),
              ),
              OutlinedButton.icon(
                onPressed: onConsultWhatsApp,
                style: OutlinedButton.styleFrom(
                  foregroundColor: WasanaColors.ivoryBackground,
                  side: const BorderSide(color: WasanaColors.champagneGold),
                  minimumSize: const Size(0, 44),
                ),
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: const Text('WhatsApp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HighlightsGrid extends StatelessWidget {
  const _HighlightsGrid();

  static const List<({IconData icon, String title, String subtitle})> _items =
      <({IconData icon, String title, String subtitle})>[
        (
          icon: Icons.event_available_outlined,
          title: 'Perencanaan Terarah',
          subtitle: 'Pendampingan & meeting sebelum hari acara.',
        ),
        (
          icon: Icons.groups_outlined,
          title: 'Tim Berpengalaman',
          subtitle: 'Crew hadir 1 jam lebih awal memastikan kesiapan.',
        ),
        (
          icon: Icons.handshake_outlined,
          title: 'Koordinasi Vendor',
          subtitle: 'Konfirmasi loading & kelancaran seluruh vendor.',
        ),
        (
          icon: Icons.favorite_outline_rounded,
          title: 'Konsultasi Gratis',
          subtitle: 'Komunikasi hangat dan transparan bersama admin.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 500 ? 2 : 1;
        final width = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - WasanaSpacing.sm) / 2;

        return Wrap(
          spacing: WasanaSpacing.sm,
          runSpacing: WasanaSpacing.sm,
          children: _items
              .map(
                (item) => SizedBox(
                  width: width,
                  child: AppCard(
                    padding: const EdgeInsets.all(WasanaSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          item.icon,
                          size: 20,
                          color: WasanaColors.champagneGold,
                        ),
                        const SizedBox(width: WasanaSpacing.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                item.title,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _GalleryPreviewTile extends StatelessWidget {
  const _GalleryPreviewTile({required this.item, required this.onTap});

  final GalleryItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage =
        !item.isPlaceholder &&
        item.imageUrl != null &&
        item.imageUrl!.trim().isNotEmpty;

    return SizedBox(
      width: 190,
      child: AppCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: hasImage
                  ? Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _GalleryPlaceholderBox(),
                    )
                  : const _GalleryPlaceholderBox(),
            ),
            Padding(
              padding: const EdgeInsets.all(WasanaSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (item.category != null && item.category!.trim().isNotEmpty)
                    Text(
                      item.isPlaceholder
                          ? '${item.category!} • Placeholder'
                          : item.category!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryPlaceholderBox extends StatelessWidget {
  const _GalleryPlaceholderBox();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: WasanaColors.darkBrown),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(WasanaSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.photo_outlined,
                color: WasanaColors.champagneGold,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                'Placeholder Aset Resmi',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: WasanaColors.champagneGoldLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactFooter extends StatelessWidget {
  const _ContactFooter({required this.settings});

  final AppSettingsModel settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Informasi Kontak', style: theme.textTheme.titleSmall),
          const SizedBox(height: WasanaSpacing.xs),
          _FooterRow(
            icon: Icons.phone_outlined,
            text: 'WhatsApp: ${settings.whatsappDisplay}',
          ),
          _FooterRow(
            icon: Icons.schedule_outlined,
            text: settings.operationalHours != null
                ? '${settings.operationalHours} (${settings.operationalTimezone})'
                : 'Zona waktu layanan: ${settings.operationalTimezone}',
          ),
          if (settings.contactAddress != null)
            _FooterRow(
              icon: Icons.location_on_outlined,
              text: settings.contactAddress!,
            ),
          if (settings.contactEmail != null)
            _FooterRow(
              icon: Icons.email_outlined,
              text: settings.contactEmail!,
            ),
          if (settings.instagram != null)
            _FooterRow(
              icon: Icons.camera_alt_outlined,
              text: 'Instagram: ${settings.instagram!}',
            ),
          if (settings.tiktok != null)
            _FooterRow(
              icon: Icons.music_note_outlined,
              text: 'TikTok: ${settings.tiktok!}',
            ),
        ],
      ),
    );
  }
}

class _FooterRow extends StatelessWidget {
  const _FooterRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 15, color: WasanaColors.champagneGold),
          const SizedBox(width: WasanaSpacing.xs),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeletonView extends StatelessWidget {
  const _HomeSkeletonView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      children: const <Widget>[
        AppCard(child: SizedBox(height: 120)),
        SizedBox(height: WasanaSpacing.md),
        AppCard(child: SizedBox(height: 160)),
        SizedBox(height: WasanaSpacing.md),
        LoadingWidget(message: 'Menyiapkan beranda WASANA...'),
      ],
    );
  }
}
