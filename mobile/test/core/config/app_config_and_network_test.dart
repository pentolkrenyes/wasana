import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/core/config/app_config.dart';
import 'package:wasana_mobile/core/errors/api_error_mapper.dart';
import 'package:wasana_mobile/core/network/api_client.dart';
import 'package:wasana_mobile/core/network/api_exceptions.dart';
import 'package:wasana_mobile/core/storage/secure_storage_service.dart';
import 'package:wasana_mobile/shared/models/booking_model.dart';
import 'package:wasana_mobile/shared/models/booking_status.dart';
import 'package:wasana_mobile/shared/models/package_model.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _StubHttpAdapter implements HttpClientAdapter {
  _StubHttpAdapter(this.handler);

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

void main() {
  group('AppConfig', () {
    test(
      'defaults to production https://api.wasana.web.id without dart-define',
      () {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(AppConfig.defaultApiBaseUrl, 'https://api.wasana.web.id');
        expect(AppConfig.apiBaseUrl, 'https://api.wasana.web.id/api/v1');
        expect(
          container.read(apiBaseUrlProvider),
          'https://api.wasana.web.id/api/v1',
        );
        expect(
          container.read(apiClientProvider).rawDio.options.baseUrl,
          'https://api.wasana.web.id/api/v1',
        );
        expect(
          AppConfig.resolveBaseUrl(
            env: AppEnvironment.development,
            definedApiBaseUrl: '',
            platform: TargetPlatform.android,
            isWeb: false,
          ),
          'https://api.wasana.web.id/api/v1',
        );
        expect(
          AppConfig.resolveBaseUrl(
            env: AppEnvironment.development,
            definedApiBaseUrl: '',
            platform: TargetPlatform.iOS,
            isWeb: false,
          ),
          'https://api.wasana.web.id/api/v1',
        );
        expect(
          AppConfig.resolveBaseUrl(
            env: AppEnvironment.production,
            definedApiBaseUrl: '',
            platform: TargetPlatform.android,
            isWeb: false,
            isRelease: true,
          ),
          'https://api.wasana.web.id/api/v1',
        );
      },
    );

    test('supports custom API_BASE_URL override without duplicating /api/v1 and rejects HTTP on production/release', () {
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.development,
          definedApiBaseUrl: 'http://10.0.2.2:8000',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        'http://10.0.2.2:8000/api/v1',
      );
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.development,
          definedApiBaseUrl: 'http://192.168.1.10:8000/api/v1/',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        'http://192.168.1.10:8000/api/v1',
      );
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.production,
          definedApiBaseUrl: 'https://api.wasana.web.id',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        'https://api.wasana.web.id/api/v1',
      );
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.production,
          definedApiBaseUrl: 'https://api.wasana.web.id/',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        'https://api.wasana.web.id/api/v1',
      );
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.production,
          definedApiBaseUrl: 'https://api.wasana.id/api/v1/',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        'https://api.wasana.id/api/v1',
      );
      expect(
        () => AppConfig.resolveBaseUrl(
          env: AppEnvironment.production,
          definedApiBaseUrl: 'http://api.wasana.id/api/v1',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        throwsStateError,
      );
      expect(
        () => AppConfig.resolveBaseUrl(
          env: AppEnvironment.development,
          definedApiBaseUrl: 'http://api.wasana.web.id',
          platform: TargetPlatform.android,
          isWeb: false,
          isRelease: true,
        ),
        throwsStateError,
      );
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.development,
          definedApiBaseUrl: 'https://api.wasana.web.id',
          platform: TargetPlatform.android,
          isWeb: false,
          isRelease: true,
        ),
        'https://api.wasana.web.id/api/v1',
      );
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.production,
          definedApiBaseUrl: 'https://api.wasana.web.id',
          platform: TargetPlatform.iOS,
          isWeb: false,
          isRelease: true,
        ),
        'https://api.wasana.web.id/api/v1',
      );
      expect(
        AppConfig.resolveBaseUrl(
          env: AppEnvironment.production,
          definedApiBaseUrl: 'https://api.wasana.web.id/api/v1',
          platform: TargetPlatform.iOS,
          isWeb: false,
          isRelease: true,
        ),
        'https://api.wasana.web.id/api/v1',
      );
      expect(
        () => AppConfig.resolveBaseUrl(
          env: AppEnvironment.production,
          definedApiBaseUrl: 'http://api.wasana.web.id',
          platform: TargetPlatform.iOS,
          isWeb: false,
        ),
        throwsStateError,
      );
    });
  });

  group('SecureStorageService & ApiClient', () {
    test(
      'persists token/user and attaches Bearer header on requests',
      () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final storage = SecureStorageService();
        const user = UserModel(
          id: 10,
          name: 'Aulia Putri',
          phone: '6281234567890',
          role: UserRole.customer,
        );

        await storage.saveSession(token: '1|test-token', user: user);
        expect(await storage.readToken(), '1|test-token');
        final restored = await storage.readUser();
        expect(restored?.name, 'Aulia Putri');
        expect(restored?.role, UserRole.customer);

        String? capturedAuthHeader;
        final client = ApiClient(
          storageService: storage,
          baseUrl: 'https://api.wasana.id/api/v1',
        );
        client.rawDio.httpClientAdapter = _StubHttpAdapter((options) async {
          capturedAuthHeader = options.headers['Authorization']?.toString();
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'success': true,
              'message': 'Data paket berhasil diambil',
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 1,
                  'name': 'Paket Aruna',
                  'slug': 'paket-aruna',
                  'price': 1500000,
                  'crew_count': 4,
                  'is_active': true,
                  'features': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'id': 1,
                      'feature_name': 'MC (Master of Ceremony)',
                      'sort_order': 1,
                    },
                  ],
                },
              ],
              'meta': null,
            }),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });

        final response = await client.get<List<PackageModel>>(
          '/packages',
          decoder: (raw) => (raw as List)
              .map((e) => PackageModel.fromJson(Map<String, dynamic>.from(e)))
              .toList(),
        );

        expect(capturedAuthHeader, 'Bearer 1|test-token');
        expect(response.success, isTrue);
        expect(response.data.single.name, 'Paket Aruna');
        expect(response.data.single.price, 1500000);
      },
    );

    test(
      'triggers unauthorized cleanup on 401 and maps 409 conflict',
      () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final storage = SecureStorageService();
        await storage.writeToken('stale-token');

        var cleared = false;
        final client = ApiClient(
          storageService: storage,
          baseUrl: 'https://api.wasana.id/api/v1',
          onUnauthorized: () async {
            cleared = true;
            await storage.clearSession();
          },
        );
        client.rawDio.httpClientAdapter = _StubHttpAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'success': false,
              'message': 'Unauthenticated.',
            }),
            401,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });

        await expectLater(
          () => client.get<dynamic>('/my-bookings', decoder: (d) => d),
          throwsA(
            isA<ApiException>().having(
              (e) => e.type,
              'type',
              ApiExceptionType.unauthorized,
            ),
          ),
        );

        expect(cleared, isTrue);
        expect(await storage.readToken(), isNull);

        final conflict = ApiErrorMapper.mapHttpResponse(
          statusCode: 409,
          data: <String, dynamic>{
            'success': false,
            'message': 'Tanggal acara sudah dipesan',
            'code': 'BOOKING_DATE_CONFLICT',
          },
        );
        expect(conflict.isConflict, isTrue);
        expect(conflict.errorCode, 'BOOKING_DATE_CONFLICT');
        expect(conflict.message, 'Tanggal acara sudah dipesan');

        final rawSqlError = ApiErrorMapper.mapHttpResponse(
          statusCode: 500,
          data: <String, dynamic>{
            'message': 'SQLSTATE[HY000]: General error stack trace',
          },
        );
        expect(rawSqlError.type, ApiExceptionType.server);
        expect(rawSqlError.message, isNot(contains('SQLSTATE')));
      },
    );
  });

  group('Shared DTO parsing', () {
    test('parses BookingModel with snapshot fields and status enum', () {
      final booking = BookingModel.fromJson(<String, dynamic>{
        'id': 7,
        'booking_code': 'WSN-20261229-A1B2C3',
        'status': 'waiting_confirmation',
        'bride_name': 'Aulia',
        'groom_name': 'Bima',
        'phone': '6281234567890',
        'event_type': 'Pernikahan',
        'event_date': '2027-06-20',
        'event_time': '09:00',
        'venue': 'Pendopo Agung',
        'venue_address': 'Yogyakarta',
        'package_id': 3,
        'package_name_snapshot': 'Paket Paramita',
        'package_price_snapshot': 2500000,
        'package_features_snapshot': <String>['MC', 'Qori'],
      });

      expect(booking.status, BookingStatus.waitingConfirmation);
      expect(booking.coupleName, 'Aulia & Bima');
      expect(booking.packagePriceSnapshot, 2500000);
      expect(booking.packageFeaturesSnapshot, <String>['MC', 'Qori']);
    });
  });
}
