import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/app_settings_model.dart';
import '../../../../shared/models/gallery_item_model.dart';
import '../../../../shared/models/package_model.dart';

class PaginatedGalleryResult {
  const PaginatedGalleryResult({required this.items, required this.meta});

  final List<GalleryItemModel> items;
  final PaginationMeta? meta;
}

/// Sumber data API publik WASANA (`/settings`, `/packages`, `/gallery`).
class PublicContentRemoteDataSource {
  PublicContentRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<AppSettingsModel> getSettings() async {
    final response = await _apiClient.get<AppSettingsModel>(
      '/settings',
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return AppSettingsModel.fromJson(map);
      },
    );
    return response.data;
  }

  Future<List<PackageModel>> getPackages() async {
    final response = await _apiClient.get<List<PackageModel>>(
      '/packages',
      decoder: (rawData) {
        if (rawData is! List) {
          return const <PackageModel>[];
        }
        return rawData
            .whereType<Map>()
            .map(
              (item) => PackageModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .where((pkg) => pkg.isActive)
            .toList(growable: false);
      },
    );
    return response.data;
  }

  Future<PackageModel> getPackageDetail(int id) async {
    final response = await _apiClient.get<PackageModel>(
      '/packages/$id',
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return PackageModel.fromJson(map);
      },
    );
    return response.data;
  }

  Future<PaginatedGalleryResult> getGallery({
    String? category,
    int page = 1,
    int perPage = 12,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (category != null && category.trim().isNotEmpty) {
      query['category'] = category.trim();
    }

    final response = await _apiClient.get<List<GalleryItemModel>>(
      '/gallery',
      queryParameters: query,
      decoder: (rawData) {
        if (rawData is! List) {
          return const <GalleryItemModel>[];
        }
        return rawData
            .whereType<Map>()
            .map(
              (item) =>
                  GalleryItemModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    return PaginatedGalleryResult(items: response.data, meta: response.meta);
  }
}
