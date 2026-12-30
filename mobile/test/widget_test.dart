import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets(
    'Splash screen displays official logo and navigates guest to Welcome',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            homeContentProvider.overrideWith(_StubHomeNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );

      expect(find.byKey(const Key('splash-official-logo')), findsOneWidget);
      expect(find.byKey(const Key('splash-loading-dots')), findsOneWidget);
      expect(find.text('Wedding Organizer'), findsNothing);

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wasana-official-logo')), findsOneWidget);
      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
      expect(find.text('Jelajahi Layanan WASANA'), findsOneWidget);

      await tester.tap(find.text('Jelajahi Layanan WASANA'));
      await tester.pumpAndSettle();
      expect(find.text('Halo, Calon Pengantin'), findsNothing);
      expect(find.text('Selamat Datang, Calon Pengantin'), findsOneWidget);
    },
  );

  testWidgets(
    'Customer navigation shell switches all 4 tabs without overflow on 320px width',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.reset);

      final container = ProviderContainer(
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
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WasanaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Paket'), findsOneWidget);
      expect(find.text('Booking Saya'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      expect(tester.getBottomLeft(find.byType(NavigationBar)).dy, 640.0);

      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Paket Layanan'), findsOneWidget);

      await tester.tap(find.text('Booking Saya'));
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Booking'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Aulia Putri'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Admin navigation shell renders AdminTheme and switches all 5 modules on phone and tablet',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.reset);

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
      await tester.pumpAndSettle();

      expect(find.text('Halo, Admin WASANA'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(tester.getBottomLeft(find.byType(NavigationBar)).dy, 640.0);

      await tester.tap(find.text('Booking'));
      await tester.pumpAndSettle();
      expect(find.text('Kelola Booking'), findsOneWidget);

      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Kelola Paket'), findsOneWidget);

      await tester.tap(find.text('Klien'));
      await tester.pumpAndSettle();
      expect(find.text('Data Klien'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Profil Admin'), findsOneWidget);
      expect(find.text('Admin WASANA'), findsOneWidget);

      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'GoRouter enforces role redirect and opens contact route cleanly',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          splashDurationProvider.overrideWithValue(Duration.zero),
          authSessionProvider.overrideWith(
            () => _TestAuthSessionNotifier(
              const AuthSessionState.authenticated(customerUser),
            ),
          ),
          homeContentProvider.overrideWith(_StubHomeNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WasanaApp(),
        ),
      );
      await tester.pumpAndSettle();

      final router = container.read(routerProvider);

      router.go(AppRoutes.adminDashboard);
      await tester.pumpAndSettle();
      expect(find.text('Halo, Aulia Putri'), findsOneWidget);

      router.push(AppRoutes.contact);
      await tester.pumpAndSettle();
      expect(find.text('Kontak WASANA'), findsOneWidget);
    },
  );
}
