import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../dashboard/presentation/admin_dashboard_providers.dart';
import '../data/admin_booking_remote_data_source.dart';
import '../data/admin_booking_repository.dart';

Duration? _noAutoRetry(int retryCount, Object error) => null;

final adminBookingRemoteDataSourceProvider =
    Provider<AdminBookingRemoteDataSource>(
      (ref) => AdminBookingRemoteDataSource(ref.watch(apiClientProvider)),
    );

final adminBookingRepositoryProvider = Provider<AdminBookingRepository>(
  (ref) =>
      AdminBookingRepository(ref.watch(adminBookingRemoteDataSourceProvider)),
);

/// State daftar booking admin dengan search, status filter, tanggal, & pagination.
class AdminBookingsState {
  const AdminBookingsState({
    required this.items,
    required this.currentPage,
    required this.hasMore,
    this.search = '',
    this.selectedStatus,
    this.dateFrom,
    this.dateTo,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<BookingModel> items;
  final String search;
  final BookingStatus? selectedStatus;
  final String? dateFrom;
  final String? dateTo;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasActiveFilters =>
      search.trim().isNotEmpty ||
      selectedStatus != null ||
      dateFrom != null ||
      dateTo != null;

  AdminBookingsState copyWith({
    List<BookingModel>? items,
    String? search,
    BookingStatus? Function()? selectedStatus,
    String? Function()? dateFrom,
    String? Function()? dateTo,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? Function()? loadMoreError,
  }) {
    return AdminBookingsState(
      items: items ?? this.items,
      search: search ?? this.search,
      selectedStatus: selectedStatus != null
          ? selectedStatus()
          : this.selectedStatus,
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

class AdminBookingsNotifier extends AsyncNotifier<AdminBookingsState> {
  static const int _pageSize = 15;

  String _search = '';
  BookingStatus? _status;
  String? _dateFrom;
  String? _dateTo;

  @override
  Future<AdminBookingsState> build() async {
    final authStatus = ref.watch(authSessionProvider.select((s) => s.status));
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    _search = '';
    _status = null;
    _dateFrom = null;
    _dateTo = null;
    if (authStatus == AuthStatus.unauthenticated) {
      return const AdminBookingsState(
        items: <BookingModel>[],
        currentPage: 1,
        hasMore: false,
      );
    }
    return _fetchFirstPage();
  }

  Future<AdminBookingsState> _fetchFirstPage({int page = 1}) async {
    final result = await ref
        .read(adminBookingRepositoryProvider)
        .fetchBookings(
          search: _search,
          status: _status,
          dateFrom: _dateFrom,
          dateTo: _dateTo,
          page: page,
          perPage: _pageSize,
        );

    return AdminBookingsState(
      items: result.items,
      search: _search,
      selectedStatus: _status,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      currentPage: result.meta?.currentPage ?? page,
      hasMore: result.meta?.hasMore ?? false,
    );
  }

  Future<void> applyFilters({
    String? search,
    BookingStatus? status,
    bool clearStatus = false,
    String? dateFrom,
    String? dateTo,
    bool clearDates = false,
  }) async {
    if (search != null) {
      _search = search.trim();
    }
    if (clearStatus) {
      _status = null;
    } else if (status != null) {
      _status = status;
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

    state = const AsyncValue<AdminBookingsState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> resetFilters() async {
    _search = '';
    _status = null;
    _dateFrom = null;
    _dateTo = null;
    state = const AsyncValue<AdminBookingsState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> refresh() async {
    state = const AsyncValue<AdminBookingsState>.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue<AdminBookingsState>.data(
      current.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );

    try {
      final nextPage = current.currentPage + 1;
      final result = await ref
          .read(adminBookingRepositoryProvider)
          .fetchBookings(
            search: current.search,
            status: current.selectedStatus,
            dateFrom: current.dateFrom,
            dateTo: current.dateTo,
            page: nextPage,
            perPage: _pageSize,
          );

      state = AsyncValue<AdminBookingsState>.data(
        current.copyWith(
          items: <BookingModel>[...current.items, ...result.items],
          currentPage: result.meta?.currentPage ?? nextPage,
          hasMore: result.meta?.hasMore ?? false,
          isLoadingMore: false,
          loadMoreError: () => null,
        ),
      );
    } catch (_) {
      state = AsyncValue<AdminBookingsState>.data(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: () => 'Gagal memuat halaman booking berikutnya.',
        ),
      );
    }
  }
}

final adminBookingsProvider =
    AsyncNotifierProvider<AdminBookingsNotifier, AdminBookingsState>(
      AdminBookingsNotifier.new,
      retry: _noAutoRetry,
    );

final adminBookingDetailProvider = FutureProvider.autoDispose
    .family<BookingModel, int>((ref, bookingId) {
      return ref
          .watch(adminBookingRepositoryProvider)
          .fetchBookingDetail(bookingId);
    }, retry: _noAutoRetry);

/// Helper pembaruan status booking yang menyegarkan detail, daftar, dan dashboard.
Future<BookingModel> performAdminBookingStatusUpdate(
  WidgetRef ref, {
  required int bookingId,
  required BookingStatus targetStatus,
  String? note,
  bool includeInternalNote = false,
  String? internalNote,
}) async {
  final updated = await ref
      .read(adminBookingRepositoryProvider)
      .updateStatus(
        id: bookingId,
        status: targetStatus,
        note: note,
        includeInternalNote: includeInternalNote,
        internalNote: internalNote,
      );
  ref.invalidate(adminBookingDetailProvider(bookingId));
  ref.invalidate(adminBookingsProvider);
  ref.invalidate(adminDashboardProvider);
  return updated;
}
