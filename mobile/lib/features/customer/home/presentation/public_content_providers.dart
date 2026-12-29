import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../shared/models/app_settings_model.dart';
import '../../../../shared/models/gallery_item_model.dart';
import '../../../../shared/models/package_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../data/public_content_remote_data_source.dart';
import '../data/public_content_repository.dart';

final publicContentRemoteDataSourceProvider =
    Provider<PublicContentRemoteDataSource>(
      (ref) => PublicContentRemoteDataSource(ref.watch(apiClientProvider)),
    );

final publicContentRepositoryProvider = Provider<PublicContentRepository>(
  (ref) =>
      PublicContentRepository(ref.watch(publicContentRemoteDataSourceProvider)),
);

Duration? _noAutoRetry(int retryCount, Object error) => null;

/// Provider pengaturan publik aplikasi (`GET /api/v1/settings`).
final publicSettingsProvider = FutureProvider<AppSettingsModel>((ref) {
  return ref.watch(publicContentRepositoryProvider).fetchSettings();
}, retry: _noAutoRetry);

/// Provider agregat konten Beranda (`settings`, `packages`, `gallery` preview).
class HomeContentNotifier extends AsyncNotifier<HomeContentData> {
  @override
  Future<HomeContentData> build() {
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    return ref.watch(publicContentRepositoryProvider).fetchHomeContent();
  }

  Future<void> refresh() async {
    state = const AsyncValue<HomeContentData>.loading();
    state = await AsyncValue.guard(
      () => ref.read(publicContentRepositoryProvider).fetchHomeContent(),
    );
  }
}

final homeContentProvider =
    AsyncNotifierProvider<HomeContentNotifier, HomeContentData>(
      HomeContentNotifier.new,
      retry: _noAutoRetry,
    );

/// Provider daftar paket aktif dari backend (`GET /api/v1/packages`).
class PackagesNotifier extends AsyncNotifier<List<PackageModel>> {
  @override
  Future<List<PackageModel>> build() {
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    return ref.watch(publicContentRepositoryProvider).fetchPackages();
  }

  Future<void> refresh() async {
    state = const AsyncValue<List<PackageModel>>.loading();
    state = await AsyncValue.guard(
      () => ref.read(publicContentRepositoryProvider).fetchPackages(),
    );
  }
}

final packagesProvider =
    AsyncNotifierProvider<PackagesNotifier, List<PackageModel>>(
      PackagesNotifier.new,
      retry: _noAutoRetry,
    );

/// Provider detail satu paket aktif (`GET /api/v1/packages/{id}`).
final packageDetailProvider = FutureProvider.autoDispose
    .family<PackageModel, int>((ref, packageId) {
      return ref
          .watch(publicContentRepositoryProvider)
          .fetchPackageDetail(packageId);
    }, retry: _noAutoRetry);

/// State galeri dengan filter kategori dan pagination.
class GalleryState {
  const GalleryState({
    required this.items,
    required this.categories,
    required this.currentPage,
    required this.hasMore,
    this.selectedCategory,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<GalleryItemModel> items;
  final List<String> categories;
  final String? selectedCategory;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  GalleryState copyWith({
    List<GalleryItemModel>? items,
    List<String>? categories,
    String? Function()? selectedCategory,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? Function()? loadMoreError,
  }) {
    return GalleryState(
      items: items ?? this.items,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory != null
          ? selectedCategory()
          : this.selectedCategory,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
    );
  }
}

class GalleryNotifier extends AsyncNotifier<GalleryState> {
  static const int _pageSize = 12;

  String? _activeCategory;
  List<String> _knownCategories = const <String>[];

  @override
  Future<GalleryState> build() => _loadPage(page: 1, category: null);

  Future<GalleryState> _loadPage({
    required int page,
    required String? category,
  }) async {
    final result = await ref
        .read(publicContentRepositoryProvider)
        .fetchGallery(category: category, page: page, perPage: _pageSize);

    if (category == null) {
      final extracted =
          result.items
              .map((item) => item.category?.trim() ?? '')
              .where((cat) => cat.isNotEmpty)
              .toSet()
              .toList(growable: false)
            ..sort();
      if (extracted.isNotEmpty) {
        _knownCategories = extracted;
      }
    }

    return GalleryState(
      items: result.items,
      categories: _knownCategories,
      selectedCategory: category,
      currentPage: result.meta?.currentPage ?? page,
      hasMore: result.meta?.hasMore ?? false,
    );
  }

  Future<void> selectCategory(String? category) async {
    final normalized = (category == null || category.trim().isEmpty)
        ? null
        : category.trim();
    if (normalized == _activeCategory && state.hasValue) {
      return;
    }
    _activeCategory = normalized;
    state = const AsyncValue<GalleryState>.loading();
    state = await AsyncValue.guard(
      () => _loadPage(page: 1, category: _activeCategory),
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue<GalleryState>.loading();
    state = await AsyncValue.guard(
      () => _loadPage(page: 1, category: _activeCategory),
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue<GalleryState>.data(
      current.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );

    try {
      final nextPage = current.currentPage + 1;
      final result = await ref
          .read(publicContentRepositoryProvider)
          .fetchGallery(
            category: current.selectedCategory,
            page: nextPage,
            perPage: _pageSize,
          );

      state = AsyncValue<GalleryState>.data(
        current.copyWith(
          items: <GalleryItemModel>[...current.items, ...result.items],
          currentPage: result.meta?.currentPage ?? nextPage,
          hasMore: result.meta?.hasMore ?? false,
          isLoadingMore: false,
          loadMoreError: () => null,
        ),
      );
    } catch (error) {
      state = AsyncValue<GalleryState>.data(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: () => 'Gagal memuat galeri berikutnya.',
        ),
      );
    }
  }
}

final galleryProvider = AsyncNotifierProvider<GalleryNotifier, GalleryState>(
  GalleryNotifier.new,
  retry: _noAutoRetry,
);
