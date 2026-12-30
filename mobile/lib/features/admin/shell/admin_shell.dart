import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/asset_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/shell_back_navigation_scope.dart';
import '../../update/presentation/widgets/app_update_listener.dart';

/// Navigation shell untuk Admin WASANA dengan 5 modul manajemen:
/// Dashboard, Booking, Paket, Klien, dan Profil.
class AdminShell extends StatelessWidget {
  const AdminShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const List<_AdminDestination> _destinations = <_AdminDestination>[
    _AdminDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
    ),
    _AdminDestination(
      label: 'Booking',
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note_rounded,
    ),
    _AdminDestination(
      label: 'Paket',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
    ),
    _AdminDestination(
      label: 'Klien',
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
    ),
    _AdminDestination(
      label: 'Profil',
      icon: Icons.admin_panel_settings_outlined,
      selectedIcon: Icons.admin_panel_settings_rounded,
    ),
  ];

  void _onSelectIndex(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppUpdateListener(
      child: ShellBackNavigationScope(
        navigationShell: navigationShell,
        child: Theme(
          data: WasanaTheme.adminTheme,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;

              if (isWide) {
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
                              horizontal: WasanaSpacing.xs,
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
                        top: BorderSide(color: WasanaColors.adminBorder),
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
      ),
    );
  }
}

class _AdminDestination {
  const _AdminDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
