import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/navigation_back_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wasana_widgets.dart';
import '../../update/presentation/widgets/app_update_listener.dart';

/// Halaman pembuka publik WASANA Mobile (`/welcome`).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return AppUpdateListener(
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(WasanaSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: WasanaSpacing.maxCompactWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const WasanaWordmark(
                      tone: WasanaWordmarkTone.darkOnLight,
                      showMonogram: true,
                      showSubtitle: true,
                      showTagline: true,
                      titleFontSize: 30,
                    ),
                    const SizedBox(height: WasanaSpacing.xl),
                    AppCard(
                      padding: const EdgeInsets.all(WasanaSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Selamat Datang di WASANA',
                            style: theme.textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: WasanaSpacing.xs),
                          Text(
                            'Masuk atau buat akun calon pengantin untuk mengajukan '
                            'booking dan memantau perkembangan acara pernikahan Anda.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: WasanaSpacing.lg),
                          PrimaryButton(
                            label: 'Masuk Akun',
                            icon: Icons.login_rounded,
                            onPressed: () => context.push(AppRoutes.login),
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          OutlineButton(
                            label: 'Daftar Calon Pengantin',
                            icon: Icons.person_add_alt_1_outlined,
                            onPressed: () => context.push(AppRoutes.register),
                          ),
                          const AppDivider(label: 'atau'),
                          SecondaryButton(
                            label: 'Jelajahi Layanan WASANA',
                            icon: Icons.explore_outlined,
                            onPressed: () {
                              ref
                                  .read(
                                    guestEnteredFromWelcomeProvider.notifier,
                                  )
                                  .markFromWelcome();
                              context.go(AppRoutes.home);
                            },
                          ),
                          const SizedBox(height: WasanaSpacing.sm),
                          TextButton.icon(
                            onPressed: () => context.push(AppRoutes.contact),
                            icon: const Icon(
                              Icons.support_agent_outlined,
                              size: 18,
                              color: WasanaColors.darkBrown,
                            ),
                            label: Text(
                              'Hubungi ${AppConstants.whatsappDisplay}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: WasanaColors.darkBrown,
                              ),
                            ),
                          ),
                        ],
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
