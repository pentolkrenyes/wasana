import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/outline_button.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/wasana_wordmark.dart';

/// Halaman pembuka publik WASANA Mobile (`/welcome`).
///
/// Menjadi gerbang utama sebelum pengguna menjelajahi layanan publik atau
/// masuk akun (integrasi autentikasi penuh pada PHASE 8).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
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
                          'Jelajahi informasi layanan dan paket pernikahan kami. '
                          'Fitur login, registrasi akun, dan booking online akan '
                          'terhubung penuh pada fase berikutnya.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: WasanaSpacing.lg),
                        PrimaryButton(
                          label: 'Jelajahi Layanan',
                          icon: Icons.explore_outlined,
                          onPressed: () => context.go(AppRoutes.home),
                        ),
                        const SizedBox(height: WasanaSpacing.sm),
                        OutlineButton(
                          label: 'Lihat Daftar Paket',
                          icon: Icons.diamond_outlined,
                          onPressed: () => context.go(AppRoutes.packages),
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
    );
  }
}
