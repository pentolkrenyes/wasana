import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/admin_client_model.dart';

class PaginatedAdminClientsResult {
  const PaginatedAdminClientsResult({required this.items, required this.meta});

  final List<AdminClientModel> items;
  final PaginationMeta? meta;
}

/// Sumber data jarak jauh manajemen klien read-only (`/api/v1/admin/clients*`).
class AdminClientRemoteDataSource {
  AdminClientRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<PaginatedAdminClientsResult> getClients({
    String? search,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int perPage = 15,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (dateFrom != null && dateFrom.trim().isNotEmpty) {
      query['date_from'] = dateFrom.trim();
    }
    if (dateTo != null && dateTo.trim().isNotEmpty) {
      query['date_to'] = dateTo.trim();
    }

    final response = await _apiClient.get<List<AdminClientModel>>(
      '/admin/clients',
      queryParameters: query,
      decoder: (rawData) {
        if (rawData is! List) {
          return const <AdminClientModel>[];
        }
        return rawData
            .whereType<Map>()
            .map(
              (item) =>
                  AdminClientModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    return PaginatedAdminClientsResult(
      items: response.data,
      meta: response.meta,
    );
  }

  Future<AdminClientDetailModel> getClientDetail(int id) async {
    final response = await _apiClient.get<AdminClientDetailModel>(
      '/admin/clients/$id',
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return AdminClientDetailModel.fromJson(map);
      },
    );
    return response.data;
  }
}
