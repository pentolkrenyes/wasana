import '../../../../shared/models/package_model.dart';
import 'admin_package_remote_data_source.dart';
import 'package_image_picker_service.dart';

/// Repository manajemen paket admin WASANA.
class AdminPackageRepository {
  AdminPackageRepository(this._remote);

  final AdminPackageRemoteDataSource _remote;

  Future<PaginatedAdminPackagesResult> fetchPackages({
    String? search,
    bool? isActive,
    int page = 1,
    int perPage = 15,
  }) {
    return _remote.getPackages(
      search: search,
      isActive: isActive,
      page: page,
      perPage: perPage,
    );
  }

  Future<PackageModel> fetchPackageDetail(int id) =>
      _remote.getPackageDetail(id);

  Future<PackageModel> createPackage({
    required String name,
    required String description,
    required int price,
    required int crewCount,
    required bool isActive,
    required List<String> features,
    PickedPackageImage? image,
  }) {
    return _remote.createPackage(
      name: name,
      description: description,
      price: price,
      crewCount: crewCount,
      isActive: isActive,
      features: features,
      image: image,
    );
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
  }) {
    return _remote.updatePackage(
      id: id,
      name: name,
      description: description,
      price: price,
      crewCount: crewCount,
      isActive: isActive,
      features: features,
      image: image,
    );
  }

  Future<AdminPackageArchiveResult> archivePackage(int id) =>
      _remote.archivePackage(id);
}
