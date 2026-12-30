import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/app/app_router.dart';
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/features/admin/bookings/presentation/admin_booking_providers.dart';
import 'package:wasana_mobile/features/admin/clients/presentation/admin_client_providers.dart';
import 'package:wasana_mobile/features/admin/dashboard/presentation/admin_dashboard_providers.dart';
import 'package:wasana_mobile/features/admin/packages/presentation/admin_package_providers.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/features/customer/bookings/presentation/booking_providers.dart';
import 'package:wasana_mobile/features/customer/home/data/public_content_remote_data_source.dart';
import 'package:wasana_mobile/features/customer/home/data/public_content_repository.dart';
import 'package:wasana_mobile/features/customer/home/presentation/public_content_providers.dart';
import 'package:wasana_mobile/shared/models/admin_client_model.dart';
import 'package:wasana_mobile/shared/models/admin_dashboard_model.dart';
import 'package:wasana_mobile/shared/models/app_settings_model.dart';
import 'package:wasana_mobile/shared/models/booking_model.dart';
import 'package:wasana_mobile/shared/models/booking_status.dart';
import 'package:wasana_mobile/shared/models/gallery_item_model.dart';
import 'package:wasana_mobile/shared/models/package_model.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _TestAuthSessionNotifier extends AuthSessionNotifier {
  _TestAuthSessionNotifier(this._initialState);

  final AuthSessionState _initialState;

  @override
  AuthSessionState build() => _initialState;
}

class _StubHomeNotifier extends HomeContentNotifier {
  @override
  Future<HomeContentData> build() async => const HomeContentData(
    settings: AppSettingsModel(
      businessName: 'WASANA Wedding Organizer',
      tagline: 'Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.',
      whatsappDisplay: '0858 6975 7356',
      whatsappNumber: '6285869757356',
      whatsappUrl: 'https://wa.me/6285869757356',
      operationalTimezone: 'Asia/Jakarta',
    ),
    packages: <PackageModel>[],
    galleryPreview: PaginatedGalleryResult(
      items: <GalleryItemModel>[],
      meta: null,
    ),
  );
}

class _StubPackagesNotifier extends PackagesNotifier {
  @override
  Future<List<PackageModel>> build() async => const <PackageModel>[];
}

class _StubMyBookingsNotifier extends MyBookingsNotifier {
  @override
  Future<MyBookingsState> build() async => const MyBookingsState(
    items: <BookingModel>[],
    currentPage: 1,
    hasMore: false,
  );
}

class _StubAdminDashboardNotifier extends AdminDashboardNotifier {
  @override
  Future<AdminDashboardModel> build() async => const AdminDashboardModel(
    statistics: AdminDashboardStatistics(
      totalClients: 0,
      totalBookings: 0,
      activeBookings: 0,
      pendingBookings: 0,
      contactedBookings: 0,
      negotiationBookings: 0,
      waitingConfirmationBookings: 0,
      confirmedBookings: 0,
      completedBookings: 0,
      cancelledBookings: 0,
      upcomingEvents: 0,
      activePackages: 0,
    ),
    statusSummary: <BookingStatusCount>[],
    recentBookings: <RecentBookingItem>[],
    upcomingEvents: <UpcomingEventItem>[],
  );
}

class _StubAdminBookingsNotifier extends AdminBookingsNotifier {
  @override
  Future<AdminBookingsState> build() async => const AdminBookingsState(
    items: <BookingModel>[],
    currentPage: 1,
    hasMore: false,
  );
}

class _StubAdminPackagesNotifier extends AdminPackagesNotifier {
  @override
  Future<AdminPackagesState> build() async => const AdminPackagesState(
    items: <PackageModel>[],
    currentPage: 1,
    hasMore: false,
  );
}

class _StubAdminClientsNotifier extends AdminClientsNotifier {
  @override
  Future<AdminClientsState> build() async => const AdminClientsState(
    items: <AdminClientModel>[],
    currentPage: 1,
    hasMore: false,
  );
}

class _StubBookingSubmissionNotifier extends BookingSubmissionNotifier {
  _StubBookingSubmissionNotifier(this._submitted);

  final BookingModel _submitted;

  @override
  BookingSubmissionState build() =>
      BookingSubmissionState(submittedBooking: _submitted);
}

class _SystemBackSpy {
  int popAppCalls = 0;
  bool? lastFrameworkHandlesBack;
  final List<bool> history = <bool>[];
}

Future<_SystemBackSpy> _trackSystemNavigatorPops() async {
  final spy = _SystemBackSpy();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') {
          spy.popAppCalls += 1;
        } else if (call.method == 'SystemNavigator.setFrameworkHandlesBack' &&
            call.arguments is bool) {
          final value = call.arguments as bool;
          spy.lastFrameworkHandlesBack = value;
          spy.history.add(value);
        }
        return null;
      });
  return spy;
}

void main() {
  const customerUser = UserModel(
    id: 1,
    name: 'Aulia Putri',
    phone: '6281234567890',
    role: UserRole.customer,
  );

  const adminUser = UserModel(
    id: 2,
    name: 'Admin WASANA',
    phone: '6285869757356',
    email: 'admin@wasana.local',
    role: UserRole.admin,
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  final androidOnly = TargetPlatformVariant.only(TargetPlatform.android);

  testWidgets(
    'Android back button returns across Welcome -> Login -> Register before exiting',
    variant: androidOnly,
    (tester) async {
      final spy = await _trackSystemNavigatorPops();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            homeContentProvider.overrideWith(_StubHomeNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);

      await tester.tap(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.ensureVisible(find.text('Daftar Akun Calon Pengantin'));
      await tester.tap(find.text('Daftar Akun Calon Pengantin'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isFalse);

      await tester.tap(find.text('Daftar Calon Pengantin'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.ensureVisible(find.text('Masuk Akun'));
      await tester.tap(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(spy.popAppCalls, 1);
    },
  );

  testWidgets(
    'Guest flow returns across tabs and redirected Login before Welcome and exit',
    variant: androidOnly,
    (tester) async {
      final spy = await _trackSystemNavigatorPops();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            homeContentProvider.overrideWith(_StubHomeNotifier.new),
            packagesProvider.overrideWith(_StubPackagesNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jelajahi Layanan WASANA'));
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang, Calon Pengantin'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Paket Layanan'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      // Kembali dari tab Paket ke Beranda.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang, Calon Pengantin'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      // Guest menekan tab Booking Saya -> redirect ke Login -> kembali ke Beranda.
      await tester.tap(find.text('Booking Saya'));
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang, Calon Pengantin'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      // Kembali dari guest Beranda kembali ke Welcome terlebih dahulu.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(spy.popAppCalls, 1);
    },
  );

  testWidgets(
    'CustomerShell walks backwards through visited tabs until Beranda',
    variant: androidOnly,
    (tester) async {
      final spy = await _trackSystemNavigatorPops();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            authSessionProvider.overrideWith(
              () => _TestAuthSessionNotifier(
                const AuthSessionState.authenticated(customerUser),
              ),
            ),
            homeContentProvider.overrideWith(_StubHomeNotifier.new),
            packagesProvider.overrideWith(_StubPackagesNotifier.new),
            myBookingsProvider.overrideWith(_StubMyBookingsNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(spy.lastFrameworkHandlesBack, isFalse);

      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Paket Layanan'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.tap(find.text('Booking Saya'));
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Booking'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Aulia Putri'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      // Mundur: Profil -> Booking Saya -> Paket -> Beranda.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Booking'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Paket Layanan'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Halo, Aulia Putri'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isFalse);

      // Menekan kembali pada tab Beranda keluar aplikasi.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(spy.popAppCalls, 1);
    },
  );

  testWidgets(
    'AdminShell walks backwards through visited modules until Dashboard',
    variant: androidOnly,
    (tester) async {
      final spy = await _trackSystemNavigatorPops();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            authSessionProvider.overrideWith(
              () => _TestAuthSessionNotifier(
                const AuthSessionState.authenticated(adminUser),
              ),
            ),
            adminDashboardProvider.overrideWith(
              _StubAdminDashboardNotifier.new,
            ),
            adminBookingsProvider.overrideWith(_StubAdminBookingsNotifier.new),
            adminPackagesProvider.overrideWith(_StubAdminPackagesNotifier.new),
            adminClientsProvider.overrideWith(_StubAdminClientsNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(spy.lastFrameworkHandlesBack, isFalse);

      await tester.tap(find.text('Booking'));
      await tester.pumpAndSettle();
      expect(find.text('Kelola Booking'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Kelola Paket'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.tap(find.text('Klien'));
      await tester.pumpAndSettle();
      expect(find.text('Data Klien'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Profil Admin'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Data Klien'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Kelola Paket'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Kelola Booking'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Halo, Admin WASANA'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(spy.popAppCalls, 1);
    },
  );

  testWidgets(
    'BookingSuccessScreen back button navigates to Booking Saya instead of exiting',
    variant: androidOnly,
    (tester) async {
      final spy = await _trackSystemNavigatorPops();
      const submittedBooking = BookingModel(
        id: 11,
        bookingCode: 'WSN-20261230-BACK1',
        status: BookingStatus.pending,
        brideName: 'Aulia Putri',
        groomName: 'Raka Pratama',
        phone: '6281234567890',
        eventType: 'Akad & Resepsi',
        eventDate: '2027-07-14',
        eventTime: '09:00',
        venue: 'Pendopo Agung',
        venueAddress: 'Jl. Sudirman No. 12',
        packageId: 1,
        packageNameSnapshot: 'Paket Aruna',
        packagePriceSnapshot: 1500000,
      );

      final container = ProviderContainer(
        overrides: [
          splashDurationProvider.overrideWithValue(Duration.zero),
          authSessionProvider.overrideWith(
            () => _TestAuthSessionNotifier(
              const AuthSessionState.authenticated(customerUser),
            ),
          ),
          bookingSubmissionProvider.overrideWith(
            () => _StubBookingSubmissionNotifier(submittedBooking),
          ),
          homeContentProvider.overrideWith(_StubHomeNotifier.new),
          myBookingsProvider.overrideWith(_StubMyBookingsNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WasanaApp(),
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      container.read(routerProvider).go(AppRoutes.bookingSuccess);
      await tester.pumpAndSettle();
      expect(find.text('Booking Terkirim'), findsOneWidget);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Booking'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isTrue);

      // Dari Booking Saya kembali lagi menuju Beranda.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Halo, Aulia Putri'), findsOneWidget);
      expect(spy.popAppCalls, 0);
      expect(spy.lastFrameworkHandlesBack, isFalse);
    },
  );
}
