import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/core/network/api_client.dart';
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/core/theme/app_theme.dart';
import 'package:wasana_mobile/features/admin/dashboard/presentation/admin_dashboard_screen.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/shared/models/admin_dashboard_model.dart';
import 'package:wasana_mobile/shared/models/booking_status.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _AdminDashboardStubAdapter implements HttpClientAdapter {
  _AdminDashboardStubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);
}

ResponseBody _jsonBody(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

class _StubAdminSessionNotifier extends AuthSessionNotifier {
  _StubAdminSessionNotifier(this._initialState);

  final AuthSessionState _initialState;

  @override
  AuthSessionState build() => _initialState;
}

Map<String, dynamic> _sampleDashboardPayload({bool emptyLists = false}) {
  return <String, dynamic>{
    'success': true,
    'message': 'Ringkasan dashboard admin berhasil diambil',
    'data': <String, dynamic>{
      'statistics': <String, dynamic>{
        'total_clients': 12,
        'total_bookings': 18,
        'active_bookings': 15,
        'pending_bookings': 4,
        'contacted_bookings': 2,
        'negotiation_bookings': 3,
        'waiting_confirmation_bookings': 1,
        'confirmed_bookings': 5,
        'completed_bookings': 2,
        'cancelled_bookings': 1,
        'upcoming_events': 4,
        'active_packages': 3,
      },
      'status_summary': <Map<String, dynamic>>[
        <String, dynamic>{
          'status': 'pending',
          'label': 'Menunggu Diproses',
          'count': 4,
        },
        <String, dynamic>{
          'status': 'contacted',
          'label': 'Sudah Dihubungi',
          'count': 2,
        },
        <String, dynamic>{
          'status': 'negotiation',
          'label': 'Konsultasi',
          'count': 3,
        },
        <String, dynamic>{
          'status': 'waiting_confirmation',
          'label': 'Menunggu Konfirmasi',
          'count': 1,
        },
        <String, dynamic>{
          'status': 'confirmed',
          'label': 'Dikonfirmasi',
          'count': 5,
        },
        <String, dynamic>{
          'status': 'completed',
          'label': 'Selesai',
          'count': 2,
        },
        <String, dynamic>{
          'status': 'cancelled',
          'label': 'Dibatalkan',
          'count': 1,
        },
      ],
      'recent_bookings': emptyLists
          ? <Map<String, dynamic>>[]
          : <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 31,
                'booking_code': 'WSN-20261229-A1B2C3',
                'couple_name': 'Nadia Putri & Farhan Akbar',
                'event_date': '2027-06-20',
                'package_name_snapshot': 'Paket Paramita',
                'package_price_snapshot': 2500000,
                'status': 'pending',
                'status_label': 'Menunggu Diproses',
                'created_at': '2026-12-29T10:00:00+07:00',
              },
            ],
      'upcoming_events': emptyLists
          ? <Map<String, dynamic>>[]
          : <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 29,
                'booking_code': 'WSN-20261228-Z9Y8X7',
                'couple_name': 'Sinta Dewi & Bagus Adi',
                'event_date': '2027-07-12',
                'event_time': '09:00',
                'venue': 'Pendopo Agung Jogja',
                'package_name_snapshot': 'Paket Maheswara',
                'status': 'confirmed',
                'status_label': 'Dikonfirmasi',
              },
            ],
    },
    'meta': null,
  };
}

void main() {
  const adminUser = UserModel(
    id: 2,
    name: 'Admin WASANA',
    phone: '6285869757356',
    email: 'admin@wasana.local',
    role: UserRole.admin,
  );

  const customerUser = UserModel(
    id: 9,
    name: 'Siti Aisyah',
    phone: '6281234567890',
    role: UserRole.customer,
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'wasana_access_token': '10|adminToken',
    });
  });

  group('Admin Authentication & Route Guard', () {
    test('enforces role boundaries for all new admin routes', () {
      const guest = AuthSessionState.unauthenticated();
      const customer = AuthSessionState.authenticated(customerUser);
      const admin = AuthSessionState.authenticated(adminUser);

      final adminRoutes = <String>[
        AppRoutes.adminDashboard,
        AppRoutes.adminBookings,
        AppRoutes.adminBookingDetailPath(12),
        AppRoutes.adminPackages,
        AppRoutes.adminPackageCreate,
        AppRoutes.adminPackageDetailPath(2),
        AppRoutes.adminPackageEditPath(2),
        AppRoutes.adminClients,
        AppRoutes.adminClientDetailPath(5),
        AppRoutes.adminProfile,
        AppRoutes.adminProfileEdit,
        AppRoutes.adminChangePassword,
      ];

      for (final path in adminRoutes) {
        expect(
          AppRoutes.evaluateRedirect(location: path, authState: guest),
          AppRoutes.login,
          reason: 'Guest should redirect to login for $path',
        );
        expect(
          AppRoutes.evaluateRedirect(location: path, authState: customer),
          AppRoutes.home,
          reason: 'Customer should redirect to home for $path',
        );
        expect(
          AppRoutes.evaluateRedirect(location: path, authState: admin),
          isNull,
          reason: 'Admin should access $path cleanly',
        );
      }

      // Admin trying customer/public routes redirects back to adminDashboard.
      expect(
        AppRoutes.evaluateRedirect(location: AppRoutes.home, authState: admin),
        AppRoutes.adminDashboard,
      );
      expect(
        AppRoutes.evaluateRedirect(location: AppRoutes.login, authState: admin),
        AppRoutes.adminDashboard,
      );
    });

    testWidgets(
      'HTTP 401 on admin endpoint clears session and redirects to login',
      (tester) async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'wasana_access_token': '10|expiredToken',
        });

        final container = ProviderContainer(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            authSessionProvider.overrideWith(
              () => _StubAdminSessionNotifier(
                const AuthSessionState.authenticated(adminUser),
              ),
            ),
            apiClientProvider.overrideWith((ref) {
              final client = ApiClient(
                storageService: ref.watch(secureStorageServiceProvider),
                baseUrl: 'https://api.wasana.test/api/v1',
                onUnauthorized: () =>
                    ref.read(authSessionProvider.notifier).clearSession(),
              );
              client.rawDio.httpClientAdapter = _AdminDashboardStubAdapter((
                options,
              ) async {
                return _jsonBody(<String, dynamic>{
                  'success': false,
                  'message': 'Unauthenticated.',
                }, 401);
              });
              return client;
            }),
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

        expect(
          container.read(authSessionProvider).status,
          AuthStatus.unauthenticated,
        );
        expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      },
    );
  });

  group('AdminDashboardModel & AdminDashboardScreen', () {
    test('parses all 11 backend statistics and status summary cleanly', () {
      final raw = _sampleDashboardPayload()['data'] as Map<String, dynamic>;
      final model = AdminDashboardModel.fromJson(raw);

      expect(model.statistics.totalClients, 12);
      expect(model.statistics.totalBookings, 18);
      expect(model.statistics.pendingBookings, 4);
      expect(model.statistics.contactedBookings, 2);
      expect(model.statistics.negotiationBookings, 3);
      expect(model.statistics.waitingConfirmationBookings, 1);
      expect(model.statistics.confirmedBookings, 5);
      expect(model.statistics.completedBookings, 2);
      expect(model.statistics.cancelledBookings, 1);
      expect(model.statistics.upcomingEvents, 4);
      expect(model.statistics.activePackages, 3);
      expect(model.statusSummary, hasLength(7));
      expect(model.statusSummary.first.status, BookingStatus.pending);
      expect(model.recentBookings.single.packagePriceSnapshot, 2500000);
      expect(model.upcomingEvents.single.venue, 'Pendopo Agung Jogja');
    });

    testWidgets(
      'displays backend KPIs, recent bookings, upcoming events, & zero overflow on 320px width',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        String? capturedAuthHeader;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionProvider.overrideWith(
                () => _StubAdminSessionNotifier(
                  const AuthSessionState.authenticated(adminUser),
                ),
              ),
              apiClientProvider.overrideWith((ref) {
                final client = ApiClient(
                  storageService: ref.watch(secureStorageServiceProvider),
                  baseUrl: 'https://api.wasana.test/api/v1',
                );
                client.rawDio.httpClientAdapter = _AdminDashboardStubAdapter((
                  options,
                ) async {
                  capturedAuthHeader = options.headers['Authorization']
                      ?.toString();
                  return _jsonBody(_sampleDashboardPayload(), 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: const AdminDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(capturedAuthHeader, 'Bearer 10|adminToken');
        expect(find.text('Halo, Admin WASANA'), findsOneWidget);
        expect(find.text('Total Klien'), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
        expect(find.text('Total Booking'), findsOneWidget);
        expect(find.text('18'), findsOneWidget);
        expect(find.text('WSN-20261229-A1B2C3'), findsOneWidget);
        expect(find.text('Rp2.500.000'), findsOneWidget);
        expect(find.textContaining('Pendopo Agung Jogja'), findsOneWidget);
        expect(find.textContaining('Pendapatan'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('shows error state and retries cleanly when HTTP 500 fails', (
      tester,
    ) async {
      var calls = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(
              () => _StubAdminSessionNotifier(
                const AuthSessionState.authenticated(adminUser),
              ),
            ),
            apiClientProvider.overrideWith((ref) {
              final client = ApiClient(
                storageService: ref.watch(secureStorageServiceProvider),
                baseUrl: 'https://api.wasana.test/api/v1',
              );
              client.rawDio.httpClientAdapter = _AdminDashboardStubAdapter((
                options,
              ) async {
                calls++;
                if (calls == 1) {
                  return _jsonBody(<String, dynamic>{
                    'success': false,
                    'message': 'Server bermasalah',
                  }, 500);
                }
                return _jsonBody(
                  _sampleDashboardPayload(emptyLists: true),
                  200,
                );
              });
              return client;
            }),
          ],
          child: MaterialApp(
            theme: WasanaTheme.adminTheme,
            home: const AdminDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Layanan sedang mengalami kendala. Silakan coba lagi nanti.'),
        findsOneWidget,
      );
      expect(find.text('Coba Lagi'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('Belum Ada Booking'), findsOneWidget);
      expect(find.text('Belum Ada Acara Mendatang'), findsOneWidget);
    });

    testWidgets('shows clear access denied notice on HTTP 403', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(
              () => _StubAdminSessionNotifier(
                const AuthSessionState.authenticated(adminUser),
              ),
            ),
            apiClientProvider.overrideWith((ref) {
              final client = ApiClient(
                storageService: ref.watch(secureStorageServiceProvider),
                baseUrl: 'https://api.wasana.test/api/v1',
              );
              client.rawDio.httpClientAdapter = _AdminDashboardStubAdapter((
                options,
              ) async {
                return _jsonBody(<String, dynamic>{
                  'success': false,
                  'message': 'Forbidden',
                }, 403);
              });
              return client;
            }),
          ],
          child: MaterialApp(
            theme: WasanaTheme.adminTheme,
            home: const AdminDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Akses Ditolak'), findsOneWidget);
      expect(
        find.text('Akses ditolak. Halaman ini khusus untuk admin WASANA.'),
        findsOneWidget,
      );
    });
  });
}
