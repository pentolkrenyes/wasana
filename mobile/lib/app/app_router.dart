import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/routing/app_routes.dart';
import '../core/routing/route_names.dart';
import '../features/admin/bookings/presentation/admin_booking_detail_screen.dart';
import '../features/admin/bookings/presentation/admin_bookings_screen.dart';
import '../features/admin/clients/presentation/admin_client_detail_screen.dart';
import '../features/admin/clients/presentation/admin_clients_screen.dart';
import '../features/admin/dashboard/presentation/admin_dashboard_screen.dart';
import '../features/admin/packages/presentation/admin_package_detail_screen.dart';
import '../features/admin/packages/presentation/admin_package_form_screen.dart';
import '../features/admin/packages/presentation/admin_packages_screen.dart';
import '../features/admin/profile/presentation/admin_profile_screen.dart';
import '../features/admin/shell/admin_shell.dart';
import '../features/auth/presentation/auth_session_provider.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/customer/bookings/presentation/booking_form_screen.dart';
import '../features/customer/bookings/presentation/booking_success_screen.dart';
import '../features/customer/bookings/presentation/booking_summary_screen.dart';
import '../features/customer/bookings/presentation/my_booking_detail_screen.dart';
import '../features/customer/bookings/presentation/my_bookings_screen.dart';
import '../features/customer/gallery/presentation/gallery_screen.dart';
import '../features/customer/home/presentation/home_screen.dart';
import '../features/customer/packages/presentation/contact_screen.dart';
import '../features/customer/packages/presentation/package_detail_screen.dart';
import '../features/customer/packages/presentation/package_list_screen.dart';
import '../features/customer/profile/presentation/change_password_screen.dart';
import '../features/customer/profile/presentation/edit_profile_screen.dart';
import '../features/customer/profile/presentation/profile_screen.dart';
import '../features/customer/shell/customer_shell.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';

/// Listenable jembatan antara Riverpod [authSessionProvider] dan [GoRouter.refreshListenable].
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(this._ref) {
    _subscription = _ref.listen<AuthSessionState>(authSessionProvider, (
      previous,
      next,
    ) {
      if (previous?.status != next.status || previous?.role != next.role) {
        notifyListeners();
      }
    });
  }

  final Ref _ref;
  late final ProviderSubscription<AuthSessionState> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

/// Provider konfigurasi rute GoRouter terpusat beserta role-based redirect guard.
final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final refreshNotifier = RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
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
        path: AppRoutes.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.packageDetail,
        name: RouteNames.packageDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '-';
          return PackageDetailScreen(packageId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.gallery,
        name: RouteNames.gallery,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GalleryScreen(),
      ),
      GoRoute(
        path: AppRoutes.contact,
        name: RouteNames.contact,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ContactScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookingCreate,
        name: RouteNames.bookingCreate,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final rawPackageId = state.uri.queryParameters['packageId'];
          final packageId = rawPackageId != null
              ? int.tryParse(rawPackageId)
              : null;
          return CustomerBookingFormScreen(initialPackageId: packageId);
        },
      ),
      GoRoute(
        path: AppRoutes.bookingSummary,
        name: RouteNames.bookingSummary,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BookingSummaryScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookingSuccess,
        name: RouteNames.bookingSuccess,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BookingSuccessScreen(),
      ),
      GoRoute(
        path: AppRoutes.myBookingDetail,
        name: RouteNames.myBookingDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '-';
          return MyBookingDetailScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        name: RouteNames.profileEdit,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        name: RouteNames.changePassword,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ChangePasswordScreen(),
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
                builder: (context, state) => const CustomerHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.packages,
                name: RouteNames.packages,
                builder: (context, state) => const PackageListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.myBookings,
                name: RouteNames.myBookings,
                builder: (context, state) => const MyBookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                name: RouteNames.profile,
                builder: (context, state) => const CustomerProfileScreen(),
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
                builder: (context, state) => const AdminDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminBookings,
                name: RouteNames.adminBookings,
                builder: (context, state) => const AdminBookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminPackages,
                name: RouteNames.adminPackages,
                builder: (context, state) => const AdminPackagesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminClients,
                name: RouteNames.adminClients,
                builder: (context, state) => const AdminClientsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.adminProfile,
                name: RouteNames.adminProfile,
                builder: (context, state) => const AdminProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.adminBookingDetail,
        name: RouteNames.adminBookingDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AdminBookingDetailScreen(
          bookingId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminPackageCreate,
        name: RouteNames.adminPackageCreate,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminPackageFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminPackageDetail,
        name: RouteNames.adminPackageDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AdminPackageDetailScreen(
          packageId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminPackageEdit,
        name: RouteNames.adminPackageEdit,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            AdminPackageFormScreen(packageId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.adminClientDetail,
        name: RouteNames.adminClientDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            AdminClientDetailScreen(clientId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.adminProfileEdit,
        name: RouteNames.adminProfileEdit,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminChangePassword,
        name: RouteNames.adminChangePassword,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
    ],
  );
});
