import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../shared/models/admin_client_model.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../data/admin_client_remote_data_source.dart';
import '../data/admin_client_repository.dart';

Duration? _noAutoRetry(int retryCount, Object error) => null;

final adminClientRemoteDataSourceProvider =
    Provider<AdminClientRemoteDataSource>(
      (ref) => AdminClientRemoteDataSource(ref.watch(apiClientProvider)),
    );

final adminClientRepositoryProvider = Provider<AdminClientRepository>(
  (ref) =>
      AdminClientRepository(ref.watch(adminClientRemoteDataSourceProvider)),
);

/// State daftar klien admin (read-only) dengan search, filter tanggal registrasi, & pagination.
class AdminClientsState {
  const AdminClientsState({
    required this.items,
    required this.currentPage,
    required this.hasMore,
    this.search = '',
    this.dateFrom,
    this.dateTo,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<AdminClientModel> items;
  final String search;
  final String? dateFrom;
  final String? dateTo;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasActiveFilters =>
      search.trim().isNotEmpty || dateFrom != null || dateTo != null;

  AdminClientsState copyWith({
    List<AdminClientModel>? items,
    String? search,
    String? Function()? dateFrom,
    String? Function()? dateTo,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? Function()? loadMoreError,
  }) {
    return AdminClientsState(
      items: items ?? this.items,
      search: search ?? this.search,
      dateFrom: dateFrom != null ? dateFrom() : this.dateFrom,
      dateTo: dateTo != null ? dateTo() : this.dateTo,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
    );
  }
}

class AdminClientsNotifier extends AsyncNotifier<AdminClientsState> {
  static const int _pageSize = 15;

  String _search = '';
  String? _dateFrom;
  String? _dateTo;

  @override
  Future<AdminClientsState> build() async {
    final authStatus = ref.watch(authSessionProvider.select((s) => s.status));
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    _search = '';
    _dateFrom = null;
    _dateTo = null;
    if (authStatus == AuthStatus.unauthenticated) {
      return const AdminClientsState(
        items: <AdminClientModel>[],
        currentPage: 1,
        hasMore: false,
      );
    }
    return _fetchFirstPage();
  }

  Future<AdminClientsState> _fetchFirstPage({int page = 1}) async {
    final result = await ref
        .read(adminClientRepositoryProvider)
        .fetchClients(
          search: _search,
          dateFrom: _dateFrom,
          dateTo: _dateTo,
          page: page,
          perPage: _pageSize,
        );

    return AdminClientsState(
      items: result.items,
      search: _search,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      currentPage: result.meta?.currentPage ?? page,
      hasMore: result.meta?.hasMore ?? false,
    );
  }

  Future<void> applyFilters({
    String? search,
    String? dateFrom,
    String? dateTo,
    bool clearDates = false,
  }) async {
    if (search != null) {
      _search = search.trim();
    }
    if (clearDates) {
      _dateFrom = null;
      _dateTo = null;
    } else {
      if (dateFrom != null) {
        _dateFrom = dateFrom.trim().isEmpty ? null : dateFrom.trim();
      }
      if (dateTo != null) {
        _dateTo = dateTo.trim().isEmpty ? null : dateTo.trim();
      }
    }

    state = const AsyncValue<AdminClientsState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> resetFilters() async {
    _search = '';
    _dateFrom = null;
    _dateTo = null;
    state = const AsyncValue<AdminClientsState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> refresh() async {
    state = const AsyncValue<AdminClientsState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue<AdminClientsState>.data(
      current.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );

    try {
      final nextPage = current.currentPage + 1;
      final result = await ref
          .read(adminClientRepositoryProvider)
          .fetchClients(
            search: current.search,
            dateFrom: current.dateFrom,
            dateTo: current.dateTo,
            page: nextPage,
            perPage: _pageSize,
          );

      state = AsyncValue<AdminClientsState>.data(
        current.copyWith(
          items: <AdminClientModel>[...current.items, ...result.items],
          currentPage: result.meta?.currentPage ?? nextPage,
          hasMore: result.meta?.hasMore ?? false,
          isLoadingMore: false,
          loadMoreError: () => null,
        ),
      );
    } catch (_) {
      state = AsyncValue<AdminClientsState>.data(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: () => 'Gagal memuat halaman klien berikutnya.',
        ),
      );
    }
  }
}

final adminClientsProvider =
    AsyncNotifierProvider<AdminClientsNotifier, AdminClientsState>(
      AdminClientsNotifier.new,
      retry: _noAutoRetry,
    );

final adminClientDetailProvider = FutureProvider.autoDispose
    .family<AdminClientDetailModel, int>((ref, clientId) {
      return ref
          .watch(adminClientRepositoryProvider)
          .fetchClientDetail(clientId);
    }, retry: _noAutoRetry);
