import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../shared/models/admin_dashboard_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../data/admin_dashboard_remote_data_source.dart';
import '../data/admin_dashboard_repository.dart';

Duration? _noAutoRetry(int retryCount, Object error) => null;

final adminDashboardRemoteDataSourceProvider =
    Provider<AdminDashboardRemoteDataSource>(
      (ref) => AdminDashboardRemoteDataSource(ref.watch(apiClientProvider)),
    );

final adminDashboardRepositoryProvider = Provider<AdminDashboardRepository>(
  (ref) => AdminDashboardRepository(
    ref.watch(adminDashboardRemoteDataSourceProvider),
  ),
);

/// Provider ringkasan dashboard admin (`GET /api/v1/admin/dashboard`).
class AdminDashboardNotifier extends AsyncNotifier<AdminDashboardModel> {
  @override
  Future<AdminDashboardModel> build() async {
    final authStatus = ref.watch(authSessionProvider.select((s) => s.status));
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    if (authStatus == AuthStatus.unauthenticated) {
      return const AdminDashboardModel(
        statistics: AdminDashboardStatistics(
          totalClients: 0,
          totalBookings: 0,
          activeBookings: 0,
          pendingBookings: 0,
          contactedBookings: 0,
          negotiationBookings: 0,
          waitingConfirmationBookings: 0,
          confirmedBookings: 0,
          completedBookings: 0,
          cancelledBookings: 0,
          upcomingEvents: 0,
          activePackages: 0,
        ),
        statusSummary: <BookingStatusCount>[],
        recentBookings: <RecentBookingItem>[],
        upcomingEvents: <UpcomingEventItem>[],
      );
    }
    return ref.watch(adminDashboardRepositoryProvider).fetchDashboard();
  }

  Future<void> refresh() async {
    state = const AsyncValue<AdminDashboardModel>.loading();
    state = await AsyncValue.guard(
      () => ref.read(adminDashboardRepositoryProvider).fetchDashboard(),
    );
  }
}

final adminDashboardProvider =
    AsyncNotifierProvider<AdminDashboardNotifier, AdminDashboardModel>(
      AdminDashboardNotifier.new,
      retry: _noAutoRetry,
    );
