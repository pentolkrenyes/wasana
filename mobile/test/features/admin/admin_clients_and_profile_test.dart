import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/core/network/api_client.dart';
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/core/theme/app_theme.dart';
import 'package:wasana_mobile/core/utils/whatsapp_launcher.dart';
import 'package:wasana_mobile/features/admin/clients/presentation/admin_client_detail_screen.dart';
import 'package:wasana_mobile/features/admin/clients/presentation/admin_clients_screen.dart';
import 'package:wasana_mobile/features/admin/profile/presentation/admin_profile_screen.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/features/customer/profile/presentation/change_password_screen.dart';
import 'package:wasana_mobile/features/customer/profile/presentation/edit_profile_screen.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _AdminClientsStubAdapter implements HttpClientAdapter {
  _AdminClientsStubAdapter(this.handler);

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

Map<String, dynamic> _clientSummaryJson({
  int id = 5,
  String name = 'Aulia Putri',
  String phone = '6281234567890',
  String email = 'aulia@example.com',
  int totalBookings = 2,
}) {
  return <String, dynamic>{
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'registered_at': '2026-12-20T09:00:00+07:00',
    'total_bookings': totalBookings,
    'latest_booking': <String, dynamic>{
      'id': 11,
      'booking_code': 'WSN-20261229-A1B2C3',
      'event_date': '2027-06-20',
      'package_name_snapshot': 'Paket Paramita',
      'package_price_snapshot': 2500000,
      'status': 'confirmed',
      'status_label': 'Dikonfirmasi',
      'created_at': '2026-12-29T12:15:00+07:00',
    },
    'latest_booking_at': '2026-12-29T12:15:00+07:00',
  };
}

Map<String, dynamic> _clientDetailJson() {
  return <String, dynamic>{
    ..._clientSummaryJson(),
    'status_summary': <Map<String, dynamic>>[
      <String, dynamic>{
        'status': 'confirmed',
        'label': 'Dikonfirmasi',
        'count': 1,
      },
      <String, dynamic>{
        'status': 'pending',
        'label': 'Menunggu Diproses',
        'count': 1,
      },
    ],
    'bookings': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 11,
        'booking_code': 'WSN-20261229-A1B2C3',
        'status': 'confirmed',
        'status_label': 'Dikonfirmasi',
        'bride_name': 'Aulia Putri',
        'groom_name': 'Raka Wijaya',
        'phone': '6281234567890',
        'whatsapp_url': 'https://wa.me/6281234567890',
        'event_type': 'Akad & Resepsi',
        'event_date': '2027-06-20',
        'event_time': '09:00',
        'venue': 'Pendopo Agung',
        'venue_address': 'Jl. Malioboro No. 10',
        'package_id': 3,
        'package_name_snapshot': 'Paket Paramita',
        'package_price_snapshot': 2500000,
        'package_features_snapshot': <String>['MC (Master of Ceremony)'],
      },
    ],
  };
}

class _StubAdminSessionNotifier extends AuthSessionNotifier {
  _StubAdminSessionNotifier();

  @override
  AuthSessionState build() => const AuthSessionState.authenticated(
    UserModel(
      id: 2,
      name: 'Admin WASANA',
      phone: '6285869757356',
      email: 'admin@wasana.local',
      role: UserRole.admin,
      createdAt: '2026-12-01T08:00:00+07:00',
    ),
  );
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'wasana_access_token': '10|adminToken',
    });
  });

  group('AdminClientsScreen & AdminClientDetailScreen (read-only)', () {
    testWidgets(
      'displays customer list, debounced search, pagination, and zero delete/password actions',
      (tester) async {
        final requests = <Map<String, dynamic>>[];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
              apiClientProvider.overrideWith((ref) {
                final client = ApiClient(
                  storageService: ref.watch(secureStorageServiceProvider),
                  baseUrl: 'https://api.wasana.test/api/v1',
                );
                client.rawDio.httpClientAdapter = _AdminClientsStubAdapter((
                  options,
                ) async {
                  requests.add(
                    Map<String, dynamic>.from(options.queryParameters),
                  );
                  final page = options.queryParameters['page'] ?? 1;
                  final search = options.queryParameters['search'];

                  if (search == 'Bima') {
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'OK',
                      'data': <Map<String, dynamic>>[
                        _clientSummaryJson(
                          id: 8,
                          name: 'Bima Pratama',
                          phone: '6285511223344',
                          email: 'bima@example.com',
                        ),
                      ],
                      'meta': <String, dynamic>{
                        'current_page': 1,
                        'last_page': 1,
                        'per_page': 15,
                        'total': 1,
                      },
                    }, 200);
                  }

                  if (page == 2) {
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'OK',
                      'data': <Map<String, dynamic>>[
                        _clientSummaryJson(
                          id: 6,
                          name: 'Citra Dewi',
                          phone: '6289988776655',
                          email: 'citra@example.com',
                        ),
                      ],
                      'meta': <String, dynamic>{
                        'current_page': 2,
                        'last_page': 2,
                        'per_page': 15,
                        'total': 2,
                      },
                    }, 200);
                  }

                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': <Map<String, dynamic>>[_clientSummaryJson()],
                    'meta': <String, dynamic>{
                      'current_page': 1,
                      'last_page': 2,
                      'per_page': 15,
                      'total': 2,
                    },
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: const AdminClientsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Aulia Putri'), findsOneWidget);
        expect(find.text('6281234567890'), findsOneWidget);
        expect(find.text('2 Booking'), findsOneWidget);
        expect(find.textContaining('WSN-20261229-A1B2C3'), findsOneWidget);
        // Strictly read-only
        expect(find.text('Hapus Klien'), findsNothing);
        expect(find.text('Reset Password'), findsNothing);

        // Pagination
        await tester.ensureVisible(find.text('Muat Lebih Banyak'));
        await tester.tap(find.text('Muat Lebih Banyak'));
        await tester.pumpAndSettle();
        expect(find.text('Citra Dewi'), findsOneWidget);

        // Search debounce
        await tester.enterText(find.byType(TextFormField), 'Bima');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(requests.last['search'], 'Bima');
        expect(find.text('Bima Pratama'), findsOneWidget);
      },
    );

    testWidgets(
      'displays client detail, status summary, clickable booking history, & WhatsApp launcher',
      (tester) async {
        Uri? launchedUri;
        String? pushedLocation;

        final router = GoRouter(
          initialLocation: AppRoutes.adminClientDetailPath(5),
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.adminClientDetail,
              builder: (_, state) => AdminClientDetailScreen(
                clientId: state.pathParameters['id'] ?? '',
              ),
            ),
            GoRoute(
              path: AppRoutes.adminBookingDetail,
              builder: (_, state) {
                pushedLocation = state.uri.toString();
                return Scaffold(
                  body: Text('Booking ${state.pathParameters['id']}'),
                );
              },
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
              whatsappLauncherProvider.overrideWithValue(
                WhatsAppLauncher(
                  urlLauncherFn: (uri) async {
                    launchedUri = uri;
                    return true;
                  },
                ),
              ),
              apiClientProvider.overrideWith((ref) {
                final client = ApiClient(
                  storageService: ref.watch(secureStorageServiceProvider),
                  baseUrl: 'https://api.wasana.test/api/v1',
                );
                client.rawDio.httpClientAdapter = _AdminClientsStubAdapter((
                  options,
                ) async {
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': _clientDetailJson(),
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp.router(
              theme: WasanaTheme.adminTheme,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Aulia Putri'), findsOneWidget);
        expect(find.text('6281234567890'), findsOneWidget);
        expect(find.text('aulia@example.com'), findsOneWidget);
        expect(find.text('2 booking'), findsOneWidget);
        expect(find.text('Menunggu Diproses'), findsOneWidget);
        expect(find.text('WSN-20261229-A1B2C3'), findsOneWidget);
        expect(find.text('Aulia Putri & Raka Wijaya'), findsOneWidget);

        await tester.tap(find.text('Hubungi via WhatsApp'));
        await tester.pumpAndSettle();
        expect(launchedUri?.host, 'wa.me');
        expect(launchedUri?.path, '/6281234567890');

        await tester.ensureVisible(find.text('WSN-20261229-A1B2C3'));
        await tester.tap(find.text('WSN-20261229-A1B2C3'));
        await tester.pumpAndSettle();
        expect(pushedLocation, '/admin/bookings/11');
      },
    );
  });

  group('AdminProfileScreen, Edit Profile, Change Password, & Logout', () {
    testWidgets(
      'navigates to EditProfileScreen & ChangePasswordScreen and executes backend logout clearing secure storage',
      (tester) async {
        final requests = <String>[];

        final container = ProviderContainer(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
            apiClientProvider.overrideWith((ref) {
              final client = ApiClient(
                storageService: ref.watch(secureStorageServiceProvider),
                baseUrl: 'https://api.wasana.test/api/v1',
                onUnauthorized: () =>
                    ref.read(authSessionProvider.notifier).clearSession(),
              );
              client.rawDio.httpClientAdapter = _AdminClientsStubAdapter((
                options,
              ) async {
                requests.add('${options.method} ${options.path}');
                if (options.path == '/profile' && options.method == 'GET') {
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': <String, dynamic>{
                      'id': 2,
                      'name': 'Admin WASANA',
                      'phone': '6285869757356',
                      'email': 'admin@wasana.local',
                      'role': 'admin',
                    },
                  }, 200);
                }
                if (options.path == '/profile' && options.method == 'PUT') {
                  final data = Map<String, dynamic>.from(options.data as Map);
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'Profil diperbarui',
                    'data': <String, dynamic>{
                      'id': 2,
                      'name': data['name'],
                      'phone': data['phone'],
                      'email': data['email'],
                      'role': 'admin',
                    },
                  }, 200);
                }
                if (options.path == '/change-password' &&
                    options.method == 'POST') {
                  final data = Map<String, dynamic>.from(options.data as Map);
                  if (data['current_password'] == 'SalahPassword') {
                    return _jsonBody(<String, dynamic>{
                      'success': false,
                      'message': 'Password saat ini tidak sesuai.',
                      'errors': <String, dynamic>{
                        'current_password': <String>[
                          'Password saat ini tidak sesuai.',
                        ],
                      },
                    }, 422);
                  }
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'Password berhasil diperbarui',
                  }, 200);
                }
                if (options.path == '/logout' && options.method == 'POST') {
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'Logout berhasil',
                  }, 200);
                }
                return _jsonBody(<String, dynamic>{
                  'success': true,
                  'message': 'OK',
                  'data': null,
                }, 200);
              });
              return client;
            }),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(authSessionProvider).isAdmin, isTrue);

        final router = GoRouter(
          initialLocation: AppRoutes.adminProfile,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.adminProfile,
              builder: (_, _) => const AdminProfileScreen(),
            ),
            GoRoute(
              path: AppRoutes.adminProfileEdit,
              builder: (_, _) => const EditProfileScreen(),
            ),
            GoRoute(
              path: AppRoutes.adminChangePassword,
              builder: (_, _) => const ChangePasswordScreen(),
            ),
            GoRoute(
              path: AppRoutes.welcome,
              builder: (_, _) => const Scaffold(body: Text('Welcome Landing')),
            ),
          ],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: WasanaTheme.adminTheme,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Admin WASANA'), findsOneWidget);
        expect(find.text('Role: Admin WASANA'), findsOneWidget);

        // Edit Profile
        await tester.tap(find.text('Edit Profil'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextFormField).first,
          'Admin Utama WASANA',
        );
        await tester.ensureVisible(find.text('Simpan Perubahan'));
        await tester.tap(find.text('Simpan Perubahan'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        expect(requests, contains('PUT /profile'));
        expect(find.text('Admin Utama WASANA'), findsOneWidget);

        // Change Password (test invalid old password 422, then valid update)
        await tester.tap(find.text('Ubah Password'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextFormField).at(0),
          'SalahPassword',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'AdminBaru123',
        );
        await tester.enterText(
          find.byType(TextFormField).at(2),
          'AdminBaru123',
        );
        await tester.ensureVisible(find.text('Simpan Password Baru'));
        await tester.tap(find.text('Simpan Password Baru'));
        await tester.pumpAndSettle();
        expect(
          find.text('Password saat ini tidak sesuai.'),
          findsAtLeastNWidgets(1),
        );

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'AdminPass123',
        );
        await tester.ensureVisible(find.text('Simpan Password Baru'));
        await tester.tap(find.text('Simpan Password Baru'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        expect(requests, contains('POST /change-password'));

        // Logout with confirmation
        await tester.ensureVisible(find.text('Keluar Akun Admin'));
        await tester.tap(find.text('Keluar Akun Admin'));
        await tester.pumpAndSettle();

        expect(find.text('Keluar dari Akun Admin'), findsOneWidget);
        await tester.tap(find.text('Ya, Keluar'));
        await tester.pumpAndSettle();

        expect(requests, contains('POST /logout'));
        expect(
          container.read(authSessionProvider).status,
          AuthStatus.unauthenticated,
        );
        expect(find.text('Welcome Landing'), findsOneWidget);
      },
    );
  });
}
