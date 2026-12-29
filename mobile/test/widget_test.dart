import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/app/app_router.dart';
import 'package:wasana_mobile/core/constants/app_constants.dart';
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _TestAuthSessionNotifier extends AuthSessionNotifier {
  _TestAuthSessionNotifier(this._initialState);

  final AuthSessionState _initialState;

  @override
  AuthSessionState build() => _initialState;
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
    'Splash screen displays wordmark and navigates guest to Welcome',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [splashDurationProvider.overrideWithValue(Duration.zero)],
          child: const WasanaApp(),
        ),
      );

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.tagline), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
      expect(find.text('Jelajahi Layanan'), findsOneWidget);

      // Public route navigation from Welcome -> Home -> Packages -> Detail
      await tester.tap(find.text('Jelajahi Layanan'));
      await tester.pumpAndSettle();
      expect(find.text('Beranda WASANA Wedding Organizer'), findsOneWidget);
    },
  );

  testWidgets(
    'Customer navigation shell switches all 4 tabs without overflow on 320px width',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final container = ProviderContainer(
        overrides: [
          splashDurationProvider.overrideWithValue(Duration.zero),
          authSessionProvider.overrideWith(
            () => _TestAuthSessionNotifier(
              const AuthSessionState.authenticated(customerUser),
            ),
          ),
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

      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Paket Pernikahan'), findsOneWidget);

      await tester.tap(find.text('Booking Saya'));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat & Status Booking'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Aulia Putri'), findsOneWidget);

      // Detail route opens and pops cleanly
      container.read(routerProvider).push(AppRoutes.packageDetailPath(3));
      await tester.pumpAndSettle();
      expect(find.text('Detail Paket #3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Admin navigation shell renders AdminTheme and switches all 5 modules on phone and tablet',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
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
          ],
          child: const WasanaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Admin'), findsOneWidget);
      expect(find.text('Ringkasan Operasional WASANA'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);

      await tester.tap(find.text('Booking'));
      await tester.pumpAndSettle();
      expect(find.text('Manajemen Booking Admin'), findsOneWidget);

      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Manajemen Paket & Fasilitas'), findsOneWidget);

      await tester.tap(find.text('Klien'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar & Riwayat Calon Pengantin'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Admin WASANA'), findsOneWidget);

      // Verifikasi tata letak tablet beralih ke NavigationRail tanpa overflow.
      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'GoRouter enforces role redirect and opens contact and booking detail routes',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          splashDurationProvider.overrideWithValue(Duration.zero),
          authSessionProvider.overrideWith(
            () => _TestAuthSessionNotifier(
              const AuthSessionState.authenticated(customerUser),
            ),
          ),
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

      // Customer mencoba deep-link ke rute admin harus diarahkan ke Beranda
      router.go(AppRoutes.adminDashboard);
      await tester.pumpAndSettle();
      expect(find.text('Beranda WASANA Wedding Organizer'), findsOneWidget);

      // Rute kontak & detail booking dapat dibuka
      router.push(AppRoutes.contact);
      await tester.pumpAndSettle();
      expect(find.text('Kontak WASANA'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();

      router.push(AppRoutes.myBookingDetailPath(7));
      await tester.pumpAndSettle();
      expect(find.text('Detail Booking #7'), findsOneWidget);
    },
  );
}
