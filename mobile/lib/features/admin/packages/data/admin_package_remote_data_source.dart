import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/package_model.dart';
import 'package_image_picker_service.dart';

class PaginatedAdminPackagesResult {
  const PaginatedAdminPackagesResult({required this.items, required this.meta});

  final List<PackageModel> items;
  final PaginationMeta? meta;
}

class AdminPackageArchiveResult {
  const AdminPackageArchiveResult({
    required this.packageItem,
    required this.message,
  });

  final PackageModel packageItem;
  final String message;
}

/// Sumber data jarak jauh manajemen paket admin (`/api/v1/admin/packages*`).
class AdminPackageRemoteDataSource {
  AdminPackageRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<PaginatedAdminPackagesResult> getPackages({
    String? search,
    bool? isActive,
    int page = 1,
    int perPage = 15,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (isActive != null) {
      query['is_active'] = isActive ? '1' : '0';
    }

    final response = await _apiClient.get<List<PackageModel>>(
      '/admin/packages',
      queryParameters: query,
      decoder: (rawData) {
        if (rawData is! List) {
          return const <PackageModel>[];
        }
        return rawData
            .whereType<Map>()
            .map(
              (item) => PackageModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    return PaginatedAdminPackagesResult(
      items: response.data,
      meta: response.meta,
    );
  }

  Future<PackageModel> getPackageDetail(int id) async {
    final response = await _apiClient.get<PackageModel>(
      '/admin/packages/$id',
      decoder: (rawData) {
        final map = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        return PackageModel.fromJson(map);
      },
    );
    return response.data;
  }

  Future<PackageModel> createPackage({
    required String name,
    required String description,
    required int price,
    required int crewCount,
    required bool isActive,
    required List<String> features,
    PickedPackageImage? image,
  }) async {
    if (image != null) {
      final formData = _buildMultipartFormData(
        name: name,
        description: description,
        price: price,
        crewCount: crewCount,
        isActive: isActive,
        features: features,
        image: image,
      );
      final response = await _apiClient.post<PackageModel>(
        '/admin/packages',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
        decoder: _decodePackage,
      );
      return response.data;
    }

    final response = await _apiClient.post<PackageModel>(
      '/admin/packages',
      data: <String, dynamic>{
        'name': name.trim(),
        'description': description.trim(),
        'price': price,
        'crew_count': crewCount,
        'is_active': isActive,
        'features': features.map((f) => f.trim()).toList(growable: false),
      },
      decoder: _decodePackage,
    );
    return response.data;
  }

  Future<PackageModel> updatePackage({
    required int id,
    required String name,
    required String description,
    required int price,
    required int crewCount,
    required bool isActive,
    required List<String> features,
    PickedPackageImage? image,
  }) async {
    if (image != null) {
      // Gunakan POST + _method=PATCH sesuai kontrak PHP/Laravel multipart upload.
      final formData = _buildMultipartFormData(
        name: name,
        description: description,
        price: price,
        crewCount: crewCount,
        isActive: isActive,
        features: features,
        image: image,
        methodOverride: 'PATCH',
      );
      final response = await _apiClient.post<PackageModel>(
        '/admin/packages/$id',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
        decoder: _decodePackage,
      );
      return response.data;
    }

    final response = await _apiClient.patch<PackageModel>(
      '/admin/packages/$id',
      data: <String, dynamic>{
        'name': name.trim(),
        'description': description.trim(),
        'price': price,
        'crew_count': crewCount,
        'is_active': isActive,
        'features': features.map((f) => f.trim()).toList(growable: false),
      },
      decoder: _decodePackage,
    );
    return response.data;
  }

  Future<AdminPackageArchiveResult> archivePackage(int id) async {
    final response = await _apiClient.delete<PackageModel>(
      '/admin/packages/$id',
      decoder: _decodePackage,
    );
    return AdminPackageArchiveResult(
      packageItem: response.data,
      message: response.message.isNotEmpty
          ? response.message
          : 'Paket berhasil dinonaktifkan dan diarsipkan',
    );
  }

  FormData _buildMultipartFormData({
    required String name,
    required String description,
    required int price,
    required int crewCount,
    required bool isActive,
    required List<String> features,
    required PickedPackageImage image,
    String? methodOverride,
  }) {
    final cleanFeatures = features.map((f) => f.trim()).toList(growable: false);
    final fields = <String, dynamic>{
      '_method': ?methodOverride,
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'crew_count': crewCount,
      'is_active': isActive ? '1' : '0',
      for (var i = 0; i < cleanFeatures.length; i++)
        'features[$i]': cleanFeatures[i],
      'image': MultipartFile.fromBytes(
        image.bytes,
        filename: image.fileName,
        contentType: DioMediaType('image', image.subtype),
      ),
    };
    return FormData.fromMap(fields);
  }

  static PackageModel _decodePackage(dynamic rawData) {
    final map = rawData is Map<String, dynamic>
        ? rawData
        : Map<String, dynamic>.from(rawData as Map);
    return PackageModel.fromJson(map);
  }
}
