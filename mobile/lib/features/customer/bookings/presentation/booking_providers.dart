import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/utils/uuid_generator.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/booking_status.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../data/booking_remote_data_source.dart';
import '../data/booking_repository.dart';

final bookingRemoteDataSourceProvider = Provider<BookingRemoteDataSource>(
  (ref) => BookingRemoteDataSource(ref.watch(apiClientProvider)),
);

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(ref.watch(bookingRemoteDataSourceProvider)),
);

/// Provider generator UUID agar idempotency key dapat diuji secara deterministik.
final uuidGeneratorProvider = Provider<String Function()>(
  (ref) => UuidGenerator.v4,
);

/// State alur pengajuan booking customer beserta pengikat `Idempotency-Key`.
class BookingSubmissionState {
  const BookingSubmissionState({
    this.draft,
    this.idempotencyKey,
    this.boundPayloadSignature,
    this.isSubmitting = false,
    this.errorMessage,
    this.errorStatusCode,
    this.submittedBooking,
  });

  final BookingDraft? draft;
  final String? idempotencyKey;
  final String? boundPayloadSignature;
  final bool isSubmitting;
  final String? errorMessage;
  final int? errorStatusCode;
  final BookingModel? submittedBooking;

  BookingSubmissionState copyWith({
    BookingDraft? Function()? draft,
    String? Function()? idempotencyKey,
    String? Function()? boundPayloadSignature,
    bool? isSubmitting,
    String? Function()? errorMessage,
    int? Function()? errorStatusCode,
    BookingModel? Function()? submittedBooking,
  }) {
    return BookingSubmissionState(
      draft: draft != null ? draft() : this.draft,
      idempotencyKey: idempotencyKey != null
          ? idempotencyKey()
          : this.idempotencyKey,
      boundPayloadSignature: boundPayloadSignature != null
          ? boundPayloadSignature()
          : this.boundPayloadSignature,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      errorStatusCode: errorStatusCode != null
          ? errorStatusCode()
          : this.errorStatusCode,
      submittedBooking: submittedBooking != null
          ? submittedBooking()
          : this.submittedBooking,
    );
  }
}

class BookingSubmissionNotifier extends Notifier<BookingSubmissionState> {
  @override
  BookingSubmissionState build() {
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    return const BookingSubmissionState();
  }

  /// Menyiapkan draft booking untuk ringkasan.
  ///
  /// Jika payload sama persis dengan percobaan sebelumnya, `idempotencyKey`
  /// dipertahankan agar retry pasca timeout idempotent. Jika pengguna mengubah
  /// data atau memulai booking baru, UUID baru diterbitkan.
  void prepareDraft(BookingDraft draft) {
    final signature = draft.payloadSignature;
    final shouldReuseKey =
        state.idempotencyKey != null &&
        state.boundPayloadSignature == signature;

    final nextKey = shouldReuseKey
        ? state.idempotencyKey!
        : ref.read(uuidGeneratorProvider)();

    state = state.copyWith(
      draft: () => draft,
      idempotencyKey: () => nextKey,
      boundPayloadSignature: () => signature,
      errorMessage: () => null,
      errorStatusCode: () => null,
    );
  }

  /// Mengirim booking ke `POST /api/v1/bookings` dengan proteksi double submit.
  Future<BookingModel?> submit() async {
    final activeDraft = state.draft;
    if (activeDraft == null || state.isSubmitting) {
      return null;
    }

    final signature = activeDraft.payloadSignature;
    final key =
        (state.idempotencyKey != null &&
            state.boundPayloadSignature == signature)
        ? state.idempotencyKey!
        : ref.read(uuidGeneratorProvider)();

    state = state.copyWith(
      idempotencyKey: () => key,
      boundPayloadSignature: () => signature,
      isSubmitting: true,
      errorMessage: () => null,
      errorStatusCode: () => null,
    );

    try {
      final createdBooking = await ref
          .read(bookingRepositoryProvider)
          .createBooking(draft: activeDraft, idempotencyKey: key);

      // Reset key setelah sukses agar pemesanan berikutnya memakai UUID baru.
      state = BookingSubmissionState(
        draft: activeDraft,
        submittedBooking: createdBooking,
      );

      ref.invalidate(myBookingsProvider);
      return createdBooking;
    } on ApiException catch (error) {
      final friendlyMessage = error.statusCode == 409
          ? 'Tanggal tersebut mengalami konflik dengan pemesanan lain. '
                'Silakan pilih tanggal lain atau hubungi tim WASANA.'
          : error.message;

      // Pertahankan idempotencyKey saat gagal agar retry aman tanpa booking ganda.
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: () => friendlyMessage,
        errorStatusCode: () => error.statusCode,
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: () =>
            'Gagal mengirim permintaan booking. Silakan coba lagi.',
        errorStatusCode: () => null,
      );
      return null;
    }
  }

  void clearDraft() {
    state = const BookingSubmissionState();
  }
}

final bookingSubmissionProvider =
    NotifierProvider<BookingSubmissionNotifier, BookingSubmissionState>(
      BookingSubmissionNotifier.new,
    );

/// State daftar Booking Saya dengan filter status & pagination.
class MyBookingsState {
  const MyBookingsState({
    required this.items,
    required this.currentPage,
    required this.hasMore,
    this.selectedStatus,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<BookingModel> items;
  final BookingStatus? selectedStatus;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  MyBookingsState copyWith({
    List<BookingModel>? items,
    BookingStatus? Function()? selectedStatus,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? Function()? loadMoreError,
  }) {
    return MyBookingsState(
      items: items ?? this.items,
      selectedStatus: selectedStatus != null
          ? selectedStatus()
          : this.selectedStatus,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
    );
  }
}

class MyBookingsNotifier extends AsyncNotifier<MyBookingsState> {
  static const int _pageSize = 12;

  BookingStatus? _activeStatus;

  @override
  Future<MyBookingsState> build() async {
    final authStatus = ref.watch(authSessionProvider.select((s) => s.status));
    ref.watch(authSessionProvider.select((s) => s.user?.id));
    if (authStatus == AuthStatus.unauthenticated) {
      _activeStatus = null;
      return const MyBookingsState(
        items: <BookingModel>[],
        currentPage: 1,
        hasMore: false,
      );
    }
    _activeStatus = null;
    return _loadPage(page: 1, status: null);
  }

  Future<MyBookingsState> _loadPage({
    required int page,
    required BookingStatus? status,
  }) async {
    final result = await ref
        .read(bookingRepositoryProvider)
        .fetchMyBookings(status: status, page: page, perPage: _pageSize);

    return MyBookingsState(
      items: result.items,
      selectedStatus: status,
      currentPage: result.meta?.currentPage ?? page,
      hasMore: result.meta?.hasMore ?? false,
    );
  }

  Future<void> filterByStatus(BookingStatus? status) async {
    if (status == _activeStatus && state.hasValue) {
      return;
    }
    _activeStatus = status;
    state = const AsyncValue<MyBookingsState>.loading();
    state = await AsyncValue.guard(
      () => _loadPage(page: 1, status: _activeStatus),
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue<MyBookingsState>.loading();
    state = await AsyncValue.guard(
      () => _loadPage(page: 1, status: _activeStatus),
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue<MyBookingsState>.data(
      current.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );

    try {
      final nextPage = current.currentPage + 1;
      final result = await ref
          .read(bookingRepositoryProvider)
          .fetchMyBookings(
            status: current.selectedStatus,
            page: nextPage,
            perPage: _pageSize,
          );

      state = AsyncValue<MyBookingsState>.data(
        current.copyWith(
          items: <BookingModel>[...current.items, ...result.items],
          currentPage: result.meta?.currentPage ?? nextPage,
          hasMore: result.meta?.hasMore ?? false,
          isLoadingMore: false,
          loadMoreError: () => null,
        ),
      );
    } catch (_) {
      state = AsyncValue<MyBookingsState>.data(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: () => 'Gagal memuat daftar booking berikutnya.',
        ),
      );
    }
  }
}

Duration? _noAutoRetry(int retryCount, Object error) => null;

final myBookingsProvider =
    AsyncNotifierProvider<MyBookingsNotifier, MyBookingsState>(
      MyBookingsNotifier.new,
      retry: _noAutoRetry,
    );

final myBookingDetailProvider = FutureProvider.autoDispose
    .family<BookingModel, int>((ref, bookingId) {
      return ref
          .watch(bookingRepositoryProvider)
          .fetchMyBookingDetail(bookingId);
    }, retry: _noAutoRetry);
