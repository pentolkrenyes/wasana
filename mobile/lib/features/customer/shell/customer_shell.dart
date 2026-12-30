import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/asset_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/navigation_back_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/shell_back_navigation_scope.dart';
import '../../auth/presentation/auth_session_provider.dart';
import '../../update/presentation/widgets/app_update_listener.dart';

/// Navigation shell utama untuk Customer / Calon Pengantin dengan 4 menu:
/// Beranda, Paket, Booking Saya, dan Profil.
class CustomerShell extends ConsumerWidget {
  const CustomerShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const List<_CustomerDestination> _destinations =
      <_CustomerDestination>[
        _CustomerDestination(
          label: 'Beranda',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
        ),
        _CustomerDestination(
          label: 'Paket',
          icon: Icons.diamond_outlined,
          selectedIcon: Icons.diamond_rounded,
        ),
        _CustomerDestination(
          label: 'Booking Saya',
          icon: Icons.calendar_today_outlined,
          selectedIcon: Icons.calendar_today_rounded,
        ),
        _CustomerDestination(
          label: 'Profil',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
        ),
      ];

  void _onSelectIndex(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authSessionProvider);
    final cameFromWelcome = ref.watch(guestEnteredFromWelcomeProvider);
    final allowRootBackToWelcome =
        !authState.isAuthenticated && cameFromWelcome;

    return AppUpdateListener(
      child: ShellBackNavigationScope(
        navigationShell: navigationShell,
        onRootBack: allowRootBackToWelcome
            ? () {
                ref.read(guestEnteredFromWelcomeProvider.notifier).clear();
                context.go(AppRoutes.welcome);
              }
            : null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 720;

            if (isTablet) {
              return Scaffold(
                body: SafeArea(
                  child: Row(
                    children: <Widget>[
                      NavigationRail(
                        selectedIndex: navigationShell.currentIndex,
                        onDestinationSelected: _onSelectIndex,
                        labelType: NavigationRailLabelType.all,
                        leading: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: WasanaSpacing.md,
                          ),
                          child: Image.asset(
                            AssetConfig.roundedIconAssetPath,
                            width: 42,
                            height: 42,
                            fit: BoxFit.contain,
                            semanticLabel: AppConstants.appName,
                          ),
                        ),
                        destinations: _destinations
                            .map(
                              (item) => NavigationRailDestination(
                                icon: Icon(item.icon),
                                selectedIcon: Icon(
                                  item.selectedIcon,
                                  color: WasanaColors.champagneGold,
                                ),
                                label: Text(item.label),
                              ),
                            )
                            .toList(growable: false),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: navigationShell),
                    ],
                  ),
                ),
              );
            }

            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: SafeArea(
                top: false,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: WasanaColors.borderSubtle),
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _onSelectIndex,
                    destinations: _destinations
                        .map(
                          (item) => NavigationDestination(
                            icon: Icon(item.icon),
                            selectedIcon: Icon(
                              item.selectedIcon,
                              color: WasanaColors.champagneGold,
                            ),
                            label: item.label,
                          ),
                        )
                        .toList(growable: false),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CustomerDestination {
  const _CustomerDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
