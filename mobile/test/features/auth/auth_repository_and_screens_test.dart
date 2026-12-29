import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/app/app_router.dart';
import 'package:wasana_mobile/core/network/api_client.dart';
import 'package:wasana_mobile/core/network/api_exceptions.dart';
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/core/theme/app_theme.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/features/customer/home/presentation/public_content_providers.dart';
import 'package:wasana_mobile/shared/models/app_settings_model.dart';
import 'package:wasana_mobile/shared/models/gallery_item_model.dart';
import 'package:wasana_mobile/shared/models/package_model.dart';
import 'package:wasana_mobile/features/customer/home/data/public_content_remote_data_source.dart';
import 'package:wasana_mobile/features/customer/home/data/public_content_repository.dart';

class _QueuedHttpAdapter implements HttpClientAdapter {
  _QueuedHttpAdapter(this.handler);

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

ResponseBody _jsonResponse(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

ProviderContainer _createAuthTestContainer({
  required Future<ResponseBody> Function(RequestOptions options) apiHandler,
  Duration splashDelay = Duration.zero,
}) {
  late ProviderContainer container;
  container = ProviderContainer(
    overrides: [
      splashDurationProvider.overrideWithValue(splashDelay),
      apiClientProvider.overrideWith((ref) {
        final storage = ref.watch(secureStorageServiceProvider);
        final client = ApiClient(
          storageService: storage,
          baseUrl: 'https://api.wasana.test/api/v1',
          onUnauthorized: () =>
              ref.read(authSessionProvider.notifier).clearSession(),
        );
        client.rawDio.httpClientAdapter = _QueuedHttpAdapter(apiHandler);
        return client;
      }),
      homeContentProvider.overrideWith(() => _StaticHomeNotifier()),
    ],
  );
  return container;
}

class _StaticHomeNotifier extends HomeContentNotifier {
  @override
  Future<HomeContentData> build() async {
    return const HomeContentData(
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
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('AuthSessionNotifier & Repository', () {
    test(
      'login persists token, verifies /profile, and logout clears storage',
      () async {
        var logoutCalled = false;
        final container = _createAuthTestContainer(
          apiHandler: (options) async {
            if (options.path == '/login') {
              final payload = Map<String, dynamic>.from(options.data as Map);
              expect(payload['identifier'], '6281234567890');
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Login berhasil',
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 5,
                    'name': 'Aulia Putri',
                    'phone': '6281234567890',
                    'email': 'aulia@example.com',
                    'role': 'customer',
                    'role_label': 'Calon Pengantin',
                  },
                  'token': '10|sanctumToken123',
                },
              }, 200);
            }
            if (options.path == '/profile' && options.method == 'GET') {
              expect(
                options.headers['Authorization'],
                'Bearer 10|sanctumToken123',
              );
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Profil berhasil diambil',
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 5,
                    'name': 'Aulia Putri Verified',
                    'phone': '6281234567890',
                    'email': 'aulia@example.com',
                    'role': 'customer',
                  },
                },
              }, 200);
            }
            if (options.path == '/logout') {
              logoutCalled = true;
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Logout berhasil',
                'data': null,
              }, 200);
            }
            return _jsonResponse(<String, dynamic>{'success': false}, 404);
          },
        );
        addTearDown(container.dispose);

        final user = await container
            .read(authSessionProvider.notifier)
            .login(identifier: '0812-3456-7890', password: 'SecretPass123');
        expect(user.name, 'Aulia Putri Verified');
        expect(container.read(authSessionProvider).isCustomer, isTrue);

        final storage = container.read(secureStorageServiceProvider);
        expect(await storage.readToken(), '10|sanctumToken123');

        await container.read(authSessionProvider.notifier).logout();
        expect(logoutCalled, isTrue);
        expect(await storage.readToken(), isNull);
        expect(
          container.read(authSessionProvider).status,
          AuthStatus.unauthenticated,
        );
      },
    );

    test('restoreSession verifies stored token via /profile and drops invalid 401 token', () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'wasana_access_token': '99|expiredToken',
      });

      final container = _createAuthTestContainer(
        apiHandler: (options) async {
          return _jsonResponse(<String, dynamic>{
            'success': false,
            'message': 'Unauthenticated.',
          }, 401);
        },
      );
      addTearDown(container.dispose);

      await container.read(authSessionProvider.notifier).restoreSession();
      expect(
        container.read(authSessionProvider).status,
        AuthStatus.unauthenticated,
      );
      expect(
        await container.read(secureStorageServiceProvider).readToken(),
        isNull,
      );
    });

    test(
      'restoreSession succeeds when stored token passes /profile check',
      () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'wasana_access_token': '55|validToken',
        });

        final container = _createAuthTestContainer(
          apiHandler: (options) async {
            if (options.path == '/profile') {
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Profil berhasil diambil',
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 8,
                    'name': 'Nadia Sari',
                    'phone': '628111222333',
                    'role': 'customer',
                  },
                },
              }, 200);
            }
            return _jsonResponse(<String, dynamic>{'success': false}, 404);
          },
        );
        addTearDown(container.dispose);

        await container.read(authSessionProvider.notifier).restoreSession();
        final state = container.read(authSessionProvider);
        expect(state.isAuthenticated, isTrue);
        expect(state.user?.name, 'Nadia Sari');
      },
    );

    test('throws user-friendly ApiException when login returns 401', () async {
      final container = _createAuthTestContainer(
        apiHandler: (_) async => _jsonResponse(<String, dynamic>{
          'success': false,
          'message': 'Email/WhatsApp atau password tidak valid',
        }, 401),
      );
      addTearDown(container.dispose);

      await expectLater(
        () => container
            .read(authSessionProvider.notifier)
            .login(identifier: '081234567890', password: 'WrongPassword1'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Email/WhatsApp atau password tidak valid',
          ),
        ),
      );
    });
  });

  group('Login, Register & Profile Screens', () {
    testWidgets(
      'Login failed displays friendly error then login success redirects customer to Home',
      (tester) async {
        var attempt = 0;
        final container = _createAuthTestContainer(
          apiHandler: (options) async {
            if (options.path == '/login') {
              attempt++;
              if (attempt == 1) {
                return _jsonResponse(<String, dynamic>{
                  'success': false,
                  'message': 'Email/WhatsApp atau password tidak valid',
                }, 401);
              }
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Login berhasil',
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 3,
                    'name': 'Rara Ayu',
                    'phone': '6281234567890',
                    'role': 'customer',
                  },
                  'token': '22|validCustomerToken',
                },
              }, 200);
            }
            if (options.path == '/profile') {
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 3,
                    'name': 'Rara Ayu',
                    'phone': '6281234567890',
                    'role': 'customer',
                  },
                },
              }, 200);
            }
            return _jsonResponse(<String, dynamic>{
              'success': true,
              'data': null,
            }, 200);
          },
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const WasanaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Masuk Akun'));
        await tester.pumpAndSettle();

        expect(find.text('Selamat Datang Kembali'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).first,
          '081234567890',
        );
        await tester.enterText(find.byType(TextFormField).last, 'WrongPass1');
        await tester.ensureVisible(
          find.widgetWithText(ElevatedButton, 'Masuk'),
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
        await tester.pumpAndSettle();

        expect(
          find.text('Email/WhatsApp atau password tidak valid'),
          findsOneWidget,
        );

        // Login kedua berhasil dan menuju Customer Home
        await tester.enterText(
          find.byType(TextFormField).last,
          'SecretPass123',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
        await tester.pumpAndSettle();

        expect(find.text('Halo, Rara Ayu'), findsOneWidget);
        expect(container.read(authSessionProvider).isCustomer, isTrue);
      },
    );

    testWidgets(
      'RegisterScreen validates inputs and creates customer session on success',
      (tester) async {
        final container = _createAuthTestContainer(
          apiHandler: (options) async {
            if (options.path == '/register') {
              final body = Map<String, dynamic>.from(options.data as Map);
              expect(body['phone'], '6285511223344');
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Registrasi berhasil',
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 9,
                    'name': 'Dinda Melati',
                    'phone': '6285511223344',
                    'email': 'dinda@example.com',
                    'role': 'customer',
                  },
                  'token': '30|newCustomerToken',
                },
              }, 201);
            }
            return _jsonResponse(<String, dynamic>{
              'success': true,
              'data': null,
            }, 200);
          },
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const WasanaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Daftar Calon Pengantin'));
        await tester.pumpAndSettle();

        // Validasi client-side saat form kosong
        await tester.ensureVisible(find.text('Daftar Sekarang'));
        await tester.tap(find.text('Daftar Sekarang'));
        await tester.pumpAndSettle();
        expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
        expect(find.text('Nomor WhatsApp wajib diisi'), findsOneWidget);

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Dinda Melati');
        await tester.enterText(fields.at(1), '085511223344');
        await tester.enterText(fields.at(2), 'dinda@example.com');
        await tester.enterText(fields.at(3), 'Password123');
        await tester.enterText(fields.at(4), 'Password123');

        await tester.ensureVisible(find.text('Daftar Sekarang'));
        await tester.tap(find.text('Daftar Sekarang'));
        await tester.pumpAndSettle();

        expect(find.text('Halo, Dinda Melati'), findsOneWidget);
        expect(
          await container.read(secureStorageServiceProvider).readToken(),
          '30|newCustomerToken',
        );
      },
    );

    testWidgets(
      'Admin logging in is redirected automatically to Admin Dashboard',
      (tester) async {
        final container = _createAuthTestContainer(
          apiHandler: (options) async {
            if (options.path == '/login') {
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Login berhasil',
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 1,
                    'name': 'Admin WASANA',
                    'phone': '6285869757356',
                    'role': 'admin',
                  },
                  'token': '1|adminToken',
                },
              }, 200);
            }
            if (options.path == '/profile') {
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 1,
                    'name': 'Admin WASANA',
                    'phone': '6285869757356',
                    'role': 'admin',
                  },
                },
              }, 200);
            }
            if (options.path == '/admin/dashboard') {
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'data': <String, dynamic>{
                  'statistics': <String, dynamic>{
                    'total_clients': 1,
                    'total_bookings': 1,
                    'active_bookings': 1,
                    'pending_bookings': 1,
                    'contacted_bookings': 0,
                    'negotiation_bookings': 0,
                    'waiting_confirmation_bookings': 0,
                    'confirmed_bookings': 0,
                    'completed_bookings': 0,
                    'cancelled_bookings': 0,
                    'upcoming_events': 0,
                    'active_packages': 3,
                  },
                  'status_summary': <Map<String, dynamic>>[],
                  'recent_bookings': <Map<String, dynamic>>[],
                  'upcoming_events': <Map<String, dynamic>>[],
                },
              }, 200);
            }
            return _jsonResponse(<String, dynamic>{}, 404);
          },
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const WasanaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Masuk Akun'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).first,
          '085869757356',
        );
        await tester.enterText(
          find.byType(TextFormField).last,
          'AdminStrong123',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
        await tester.pumpAndSettle();

        expect(find.text('Halo, Admin WASANA'), findsOneWidget);
        expect(container.read(authSessionProvider).isAdmin, isTrue);
      },
    );

    testWidgets(
      'Customer Profile displays API user, edits profile, and logs out cleanly',
      (tester) async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'wasana_access_token': '44|customerToken',
        });

        final container = _createAuthTestContainer(
          apiHandler: (options) async {
            if (options.path == '/profile' && options.method == 'GET') {
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 4,
                    'name': 'Citra Dewi',
                    'phone': '6281234567890',
                    'email': 'citra@example.com',
                    'role': 'customer',
                    'role_label': 'Calon Pengantin',
                    'created_at': '2026-12-20T10:00:00+07:00',
                  },
                },
              }, 200);
            }
            if (options.path == '/profile' && options.method == 'PUT') {
              final body = Map<String, dynamic>.from(options.data as Map);
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Profil berhasil diperbarui',
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 4,
                    'name': body['name'],
                    'phone': body['phone'],
                    'email': body['email'],
                    'role': 'customer',
                    'role_label': 'Calon Pengantin',
                    'created_at': '2026-12-20T10:00:00+07:00',
                  },
                },
              }, 200);
            }
            if (options.path == '/logout') {
              return _jsonResponse(<String, dynamic>{
                'success': true,
                'message': 'Logout berhasil',
                'data': null,
              }, 200);
            }
            return _jsonResponse(<String, dynamic>{}, 404);
          },
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const WasanaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();

        expect(find.text('Citra Dewi'), findsOneWidget);
        expect(find.text('6281234567890'), findsOneWidget);

        await tester.tap(find.text('Edit Profil'));
        await tester.pumpAndSettle();

        final editFields = find.byType(TextFormField);
        await tester.enterText(editFields.at(0), 'Citra Maharani');
        await tester.ensureVisible(find.text('Simpan Perubahan'));
        await tester.tap(find.text('Simpan Perubahan'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Profil'), findsOneWidget);
        expect(find.text('Citra Maharani'), findsOneWidget);

        // Tunggu SnackBar sukses selesai sebelum menggulir ke tombol Keluar Akun
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Keluar Akun'));
        await tester.tap(find.text('Keluar Akun'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ya, Keluar'));
        await tester.pumpAndSettle();

        expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
        expect(
          await container.read(secureStorageServiceProvider).readToken(),
          isNull,
        );
        expect(
          container.read(routerProvider).state.uri.path,
          AppRoutes.welcome,
        );
        expect(WasanaColors.ivoryBackground, isNotNull);
      },
    );
  });
}
