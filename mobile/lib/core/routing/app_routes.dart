import '../../features/auth/presentation/auth_session_provider.dart';

/// Definisi path URL terpusat serta aturan guard berbasis sesi dan role.
class AppRoutes {
  const AppRoutes._();

  // Public & Auth paths
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String packages = '/packages';
  static const String packageDetail = '/packages/:id';
  static const String gallery = '/gallery';
  static const String contact = '/contact';

  // Customer protected paths
  static const String bookingCreate = '/bookings/create';
  static const String bookingSummary = '/bookings/summary';
  static const String bookingSuccess = '/bookings/success';
  static const String myBookings = '/my-bookings';
  static const String myBookingDetail = '/my-bookings/:id';
  static const String profile = '/profile';
  static const String profileEdit = '/profile/edit';
  static const String changePassword = '/profile/change-password';

  // Admin protected paths
  static const String adminDashboard = '/admin/dashboard';
  static const String adminBookings = '/admin/bookings';
  static const String adminPackages = '/admin/packages';
  static const String adminClients = '/admin/clients';
  static const String adminProfile = '/admin/profile';

  static String packageDetailPath(int id) => '/packages/$id';
  static String myBookingDetailPath(int id) => '/my-bookings/$id';
  static String bookingCreatePath({int? packageId}) =>
      packageId != null ? '$bookingCreate?packageId=$packageId' : bookingCreate;

  static bool isAdminPath(String location) =>
      location == '/admin' || location.startsWith('/admin/');

  static bool isCustomerProtectedPath(String location) =>
      location == myBookings ||
      location.startsWith('$myBookings/') ||
      location == bookingCreate ||
      location.startsWith('/bookings/') ||
      location == profile ||
      location.startsWith('$profile/');

  static bool isGuestOnlyAuthPath(String location) =>
      location == welcome || location == login || location == register;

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
        return login;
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
    if (isAdminPath(location) || isGuestOnlyAuthPath(location)) {
      return home;
    }
    return null;
  }
}
