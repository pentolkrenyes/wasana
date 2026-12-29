import '../../../../shared/models/admin_client_model.dart';
import 'admin_client_remote_data_source.dart';

/// Repository klien admin (read-only).
class AdminClientRepository {
  AdminClientRepository(this._remote);

  final AdminClientRemoteDataSource _remote;

  Future<PaginatedAdminClientsResult> fetchClients({
    String? search,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int perPage = 15,
  }) {
    return _remote.getClients(
      search: search,
      dateFrom: dateFrom,
      dateTo: dateTo,
      page: page,
      perPage: perPage,
    );
  }

  Future<AdminClientDetailModel> fetchClientDetail(int id) =>
      _remote.getClientDetail(id);
}
