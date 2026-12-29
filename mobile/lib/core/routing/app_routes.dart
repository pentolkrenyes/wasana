import '../../features/auth/presentation/auth_session_provider.dart';

/// Definisi path URL terpusat serta aturan guard berbasis sesi dan role.
class AppRoutes {
  const AppRoutes._();

  // Public paths
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String packages = '/packages';
  static const String packageDetail = '/packages/:id';
  static const String contact = '/contact';

  // Customer paths
  static const String myBookings = '/my-bookings';
  static const String myBookingDetail = '/my-bookings/:id';
  static const String profile = '/profile';

  // Admin paths
  static const String adminDashboard = '/admin/dashboard';
  static const String adminBookings = '/admin/bookings';
  static const String adminPackages = '/admin/packages';
  static const String adminClients = '/admin/clients';
  static const String adminProfile = '/admin/profile';

  static String packageDetailPath(int id) => '/packages/$id';
  static String myBookingDetailPath(int id) => '/my-bookings/$id';

  static bool isAdminPath(String location) =>
      location == '/admin' || location.startsWith('/admin/');

  static bool isCustomerProtectedPath(String location) =>
      location == myBookings ||
      location.startsWith('$myBookings/') ||
      location == profile;

  static bool isPublicBrowsePath(String location) =>
      location == welcome ||
      location == home ||
      location == packages ||
      location.startsWith('$packages/') ||
      location == contact;

  /// Menentukan redirect rute berdasarkan lokasi tujuan dan status sesi saat ini.
  ///
  /// Mengembalikan `null` bila navigasi diizinkan.
  static String? evaluateRedirect({
    required String location,
    required AuthSessionState authState,
  }) {
    if (location == splash) {
      return null;
    }

    if (authState.status == AuthStatus.initializing) {
      return splash;
    }

    if (authState.status == AuthStatus.unauthenticated) {
      if (isAdminPath(location) || isCustomerProtectedPath(location)) {
        return welcome;
      }
      return null;
    }

    if (authState.isAdmin) {
      if (!isAdminPath(location)) {
        return adminDashboard;
      }
      return null;
    }

    // Authenticated customer
    if (isAdminPath(location) || location == welcome) {
      return home;
    }
    return null;
  }
}
