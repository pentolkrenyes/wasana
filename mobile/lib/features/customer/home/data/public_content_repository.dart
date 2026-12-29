import '../../../../shared/models/app_settings_model.dart';
import '../../../../shared/models/package_model.dart';
import 'public_content_remote_data_source.dart';

/// Gabungan data beranda WASANA yang dimuat langsung dari API publik.
class HomeContentData {
  const HomeContentData({
    required this.settings,
    required this.packages,
    required this.galleryPreview,
  });

  final AppSettingsModel settings;
  final List<PackageModel> packages;
  final PaginatedGalleryResult galleryPreview;
}

/// Repository konten publik untuk Beranda, Daftar Paket, Detail Paket, dan Galeri.
class PublicContentRepository {
  PublicContentRepository(this._remote);

  final PublicContentRemoteDataSource _remote;

  Future<AppSettingsModel> fetchSettings() => _remote.getSettings();

  Future<List<PackageModel>> fetchPackages() => _remote.getPackages();

  Future<PackageModel> fetchPackageDetail(int id) =>
      _remote.getPackageDetail(id);

  Future<PaginatedGalleryResult> fetchGallery({
    String? category,
    int page = 1,
    int perPage = 12,
  }) {
    return _remote.getGallery(category: category, page: page, perPage: perPage);
  }

  Future<HomeContentData> fetchHomeContent() async {
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _remote.getSettings(),
      _remote.getPackages(),
      _remote.getGallery(page: 1, perPage: 6),
    ]);

    return HomeContentData(
      settings: results[0] as AppSettingsModel,
      packages: results[1] as List<PackageModel>,
      galleryPreview: results[2] as PaginatedGalleryResult,
    );
  }
}
