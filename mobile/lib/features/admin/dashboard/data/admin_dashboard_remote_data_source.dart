import '../../../../core/network/api_client.dart';
import '../../../../shared/models/admin_dashboard_model.dart';

/// Sumber data jarak jauh untuk ringkasan dashboard admin (`GET /api/v1/admin/dashboard`).
class AdminDashboardRemoteDataSource {
  AdminDashboardRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<AdminDashboardModel> getDashboard() async {
    final response = await _apiClient.get<AdminDashboardModel>(
      '/admin/dashboard',
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return AdminDashboardModel.fromJson(map);
      },
    );
    return response.data;
  }
}
