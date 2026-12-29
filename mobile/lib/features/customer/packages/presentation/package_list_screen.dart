import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/api_error_mapper.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/package_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../home/presentation/public_content_providers.dart';

/// Halaman daftar paket aktif WASANA (`GET /api/v1/packages`).
class PackageListScreen extends ConsumerWidget {
  const PackageListScreen({super.key});

  String _friendlyError(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return ApiErrorMapper.mapHttpResponse(statusCode: 500, data: null).message;
  }

  void _handleBookingAction(
    BuildContext context,
    WidgetRef ref,
    PackageModel pkg,
  ) {
    final authState = ref.read(authSessionProvider);
    if (!authState.isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    context.push(AppRoutes.bookingCreatePath(packageId: pkg.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packagesAsync = ref.watch(packagesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Paket Layanan')),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: () => ref.read(packagesProvider.notifier).refresh(),
          child: packagesAsync.when(
            loading: () => const _PackagesSkeleton(),
            error: (error, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                SizedBox(
                  height: 440,
                  child: ErrorState(
                    message: _friendlyError(error),
                    onRetry: () =>
                        ref.read(packagesProvider.notifier).refresh(),
                  ),
                ),
              ],
            ),
            data: (packages) {
              if (packages.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: <Widget>[
                    SizedBox(
                      height: 440,
                      child: EmptyState(
                        icon: Icons.diamond_outlined,
                        title: 'Belum Ada Paket Tersedia',
                        message: 'Saat ini belum ada paket aktif yang dapat dipilih. Silakan muat ulang atau hubungi WASANA.',
                        actionLabel: 'Muat Ulang',
                        onAction: () =>
                            ref.read(packagesProvider.notifier).refresh(),
                      ),
                    ),
                  ],
                );
              }

              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(WasanaSpacing.md),
                itemCount: packages.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: WasanaSpacing.md),
                itemBuilder: (context, index) {
                  final pkg = packages[index];
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: WasanaSpacing.maxContentWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          PackageCard(
                            packageItem: pkg,
                            onTap: () => context.push(
                              AppRoutes.packageDetailPath(pkg.id),
                            ),
                          ),
                          const SizedBox(height: WasanaSpacing.xs),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: OutlineButton(
                                  label: 'Lihat Detail',
                                  onPressed: () => context.push(
                                    AppRoutes.packageDetailPath(pkg.id),
                                  ),
                                ),
                              ),
                              const SizedBox(width: WasanaSpacing.sm),
                              Expanded(
                                child: PrimaryButton(
                                  label: 'Booking',
                                  onPressed: () =>
                                      _handleBookingAction(context, ref, pkg),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PackagesSkeleton extends StatelessWidget {
  const _PackagesSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(WasanaSpacing.md),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: WasanaSpacing.md),
      itemBuilder: (context, _) => const AppCard(
        child: SizedBox(
          height: 196,
          child: LoadingWidget(
            message: 'Memuat daftar paket...',
            compact: true,
          ),
        ),
      ),
    );
  }
}
