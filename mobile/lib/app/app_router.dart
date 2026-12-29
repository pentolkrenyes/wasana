import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/routing/app_routes.dart';
import '../core/routing/route_names.dart';
import '../features/admin/bookings/presentation/admin_bookings_placeholder_screen.dart';
import '../features/admin/clients/presentation/admin_clients_placeholder_screen.dart';
import '../features/admin/dashboard/presentation/admin_dashboard_placeholder_screen.dart';
import '../features/admin/packages/presentation/admin_packages_placeholder_screen.dart';
import '../features/admin/profile/presentation/admin_profile_placeholder_screen.dart';
import '../features/admin/shell/admin_shell.dart';
import '../features/auth/presentation/auth_session_provider.dart';
import '../features/customer/bookings/presentation/customer_booking_detail_placeholder_screen.dart';
import '../features/customer/bookings/presentation/customer_bookings_placeholder_screen.dart';
import '../features/customer/home/presentation/customer_home_placeholder_screen.dart';
import '../features/customer/packages/presentation/customer_contact_placeholder_screen.dart';
import '../features/customer/packages/presentation/customer_package_detail_placeholder_screen.dart';
import '../features/customer/packages/presentation/customer_packages_placeholder_screen.dart';
import '../features/customer/profile/presentation/customer_profile_placeholder_screen.dart';
import '../features/customer/shell/customer_shell.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';

/// Listenable jembatan antara Riverpod [authSessionProvider] dan [GoRouter.refreshListenable].
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(this._ref) {
    _subscription = _ref.listen<AuthSessionState>(
      authSessionProvider,
      (_, _) => notifyListeners(),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AuthSessionState> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Provider konfigurasi rute GoRouter terpusat beserta role-based redirect guard.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authSessionProvider);
      return AppRoutes.evaluateRedirect(
        location: state.uri.path,
        authState: authState,
      );
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: RouteNames.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.packageDetail,
        name: RouteNames.packageDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '-';
          return CustomerPackageDetailPlaceholderScreen(packageId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.contact,
        name: RouteNames.contact,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CustomerContactPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.myBookingDetail,
        name: RouteNames.myBookingDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '-';
          return CustomerBookingDetailPlaceholderScreen(bookingId: id);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return CustomerShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                name: RouteNames.home,
                builder: (context, state) =>
                    const CustomerHomePlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.packages,
                name: RouteNames.packages,
                builder: (context, state) =>
                    const CustomerPackagesPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.myBookings,
                name: RouteNames.myBookings,
                builder: (context, state) =>
                    const CustomerBookingsPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                name: RouteNames.profile,
                builder: (context, state) =>
                    const CustomerProfilePlaceholderScreen(),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdminShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminDashboard,
                name: RouteNames.adminDashboard,
                builder: (context, state) =>
                    const AdminDashboardPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminBookings,
                name: RouteNames.adminBookings,
                builder: (context, state) =>
                    const AdminBookingsPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminPackages,
                name: RouteNames.adminPackages,
                builder: (context, state) =>
                    const AdminPackagesPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminClients,
                name: RouteNames.adminClients,
                builder: (context, state) =>
                    const AdminClientsPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminProfile,
                name: RouteNames.adminProfile,
                builder: (context, state) =>
                    const AdminProfilePlaceholderScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
