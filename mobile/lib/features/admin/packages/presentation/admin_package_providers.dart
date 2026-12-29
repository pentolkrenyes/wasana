import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../shared/models/package_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../dashboard/presentation/admin_dashboard_providers.dart';
import '../data/admin_package_remote_data_source.dart';
import '../data/admin_package_repository.dart';
import '../data/package_image_picker_service.dart';

Duration? _noAutoRetry(int retryCount, Object error) => null;

final adminPackageImagePickerProvider = Provider<AdminImagePickerService>(
  (ref) => AdminImagePickerService(),
);

final adminPackageRemoteDataSourceProvider =
    Provider<AdminPackageRemoteDataSource>(
      (ref) => AdminPackageRemoteDataSource(ref.watch(apiClientProvider)),
    );

final adminPackageRepositoryProvider = Provider<AdminPackageRepository>(
  (ref) =>
      AdminPackageRepository(ref.watch(adminPackageRemoteDataSourceProvider)),
);

/// State daftar paket admin dengan pencarian, filter status aktif, & pagination.
class AdminPackagesState {
  const AdminPackagesState({
    required this.items,
    required this.currentPage,
    required this.hasMore,
    this.search = '',
    this.activeFilter,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<PackageModel> items;
  final String search;
  final bool? activeFilter;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasActiveFilters => search.trim().isNotEmpty || activeFilter != null;

  AdminPackagesState copyWith({
    List<PackageModel>? items,
    String? search,
    bool? Function()? activeFilter,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? Function()? loadMoreError,
  }) {
    return AdminPackagesState(
      items: items ?? this.items,
      search: search ?? this.search,
      activeFilter: activeFilter != null ? activeFilter() : this.activeFilter,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
    );
  }
}

class AdminPackagesNotifier extends AsyncNotifier<AdminPackagesState> {
  static const int _pageSize = 15;

  String _search = '';
  bool? _activeFilter;

  @override
  Future<AdminPackagesState> build() async {
    final authStatus = ref.watch(authSessionProvider.select((s) => s.status));
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    _search = '';
    _activeFilter = null;
    if (authStatus == AuthStatus.unauthenticated) {
      return const AdminPackagesState(
        items: <PackageModel>[],
        currentPage: 1,
        hasMore: false,
      );
    }
    return _fetchFirstPage();
  }

  Future<AdminPackagesState> _fetchFirstPage({int page = 1}) async {
    final result = await ref
        .read(adminPackageRepositoryProvider)
        .fetchPackages(
          search: _search,
          isActive: _activeFilter,
          page: page,
          perPage: _pageSize,
        );

    return AdminPackagesState(
      items: result.items,
      search: _search,
      activeFilter: _activeFilter,
      currentPage: result.meta?.currentPage ?? page,
      hasMore: result.meta?.hasMore ?? false,
    );
  }

  Future<void> applyFilters({
    String? search,
    bool? activeFilter,
    bool clearActiveFilter = false,
  }) async {
    if (search != null) {
      _search = search.trim();
    }
    if (clearActiveFilter) {
      _activeFilter = null;
    } else if (activeFilter != null) {
      _activeFilter = activeFilter;
    }

    state = const AsyncValue<AdminPackagesState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> resetFilters() async {
    _search = '';
    _activeFilter = null;
    state = const AsyncValue<AdminPackagesState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> refresh() async {
    state = const AsyncValue<AdminPackagesState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue<AdminPackagesState>.data(
      current.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );

    try {
      final nextPage = current.currentPage + 1;
      final result = await ref
          .read(adminPackageRepositoryProvider)
          .fetchPackages(
            search: current.search,
            isActive: current.activeFilter,
            page: nextPage,
            perPage: _pageSize,
          );

      state = AsyncValue<AdminPackagesState>.data(
        current.copyWith(
          items: <PackageModel>[...current.items, ...result.items],
          currentPage: result.meta?.currentPage ?? nextPage,
          hasMore: result.meta?.hasMore ?? false,
          isLoadingMore: false,
          loadMoreError: () => null,
        ),
      );
    } catch (_) {
      state = AsyncValue<AdminPackagesState>.data(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: () => 'Gagal memuat daftar paket berikutnya.',
        ),
      );
    }
  }
}

final adminPackagesProvider =
    AsyncNotifierProvider<AdminPackagesNotifier, AdminPackagesState>(
      AdminPackagesNotifier.new,
      retry: _noAutoRetry,
    );

final adminPackageDetailProvider = FutureProvider.autoDispose
    .family<PackageModel, int>((ref, packageId) {
      return ref
          .watch(adminPackageRepositoryProvider)
          .fetchPackageDetail(packageId);
    }, retry: _noAutoRetry);

Future<PackageModel> performAdminCreatePackage(
  WidgetRef ref, {
  required String name,
  required String description,
  required int price,
  required int crewCount,
  required bool isActive,
  required List<String> features,
  PickedPackageImage? image,
}) async {
  final created = await ref
      .read(adminPackageRepositoryProvider)
      .createPackage(
        name: name,
        description: description,
        price: price,
        crewCount: crewCount,
        isActive: isActive,
        features: features,
        image: image,
      );
  ref.invalidate(adminPackagesProvider);
  ref.invalidate(adminDashboardProvider);
  return created;
}

Future<PackageModel> performAdminUpdatePackage(
  WidgetRef ref, {
  required int id,
  required String name,
  required String description,
  required int price,
  required int crewCount,
  required bool isActive,
  required List<String> features,
  PickedPackageImage? image,
}) async {
  final updated = await ref
      .read(adminPackageRepositoryProvider)
      .updatePackage(
        id: id,
        name: name,
        description: description,
        price: price,
        crewCount: crewCount,
        isActive: isActive,
        features: features,
        image: image,
      );
  ref.invalidate(adminPackageDetailProvider(id));
  ref.invalidate(adminPackagesProvider);
  ref.invalidate(adminDashboardProvider);
  return updated;
}

Future<AdminPackageArchiveResult> performAdminArchivePackage(
  WidgetRef ref, {
  required int id,
}) async {
  final result = await ref
      .read(adminPackageRepositoryProvider)
      .archivePackage(id);
  ref.invalidate(adminPackageDetailProvider(id));
  ref.invalidate(adminPackagesProvider);
  ref.invalidate(adminDashboardProvider);
  return result;
}
