import '../../../../shared/models/admin_dashboard_model.dart';
import 'admin_dashboard_remote_data_source.dart';

/// Repository dashboard admin WASANA.
class AdminDashboardRepository {
  AdminDashboardRepository(this._remote);

  final AdminDashboardRemoteDataSource _remote;

  Future<AdminDashboardModel> fetchDashboard() => _remote.getDashboard();
}
