import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../shared/models/admin_dashboard_model.dart';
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
  Future<AdminDashboardModel> build() {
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
