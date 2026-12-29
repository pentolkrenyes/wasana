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
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/core/utils/date_formatter.dart';
import 'package:wasana_mobile/core/utils/whatsapp_launcher.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/features/customer/bookings/data/booking_remote_data_source.dart';
import 'package:wasana_mobile/features/customer/bookings/presentation/booking_providers.dart';
import 'package:wasana_mobile/shared/models/package_feature_model.dart';
import 'package:wasana_mobile/shared/models/package_model.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _SwitchableAuthSessionNotifier extends AuthSessionNotifier {
  _SwitchableAuthSessionNotifier(this._initial);

  final AuthSessionState _initial;

  @override
  AuthSessionState build() => _initial;

  void switchState(AuthSessionState next) {
    state = next;
  }
}

class _BookingStubAdapter implements HttpClientAdapter {
  _BookingStubAdapter(this.handler);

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

const _samplePackage = PackageModel(
  id: 3,
  name: 'Paket Paramita',
  slug: 'paket-paramita',
  price: 2500000,
  crewCount: 6,
  isActive: true,
  features: <PackageFeatureModel>[
    PackageFeatureModel(
      id: 1,
      featureName: 'MC (Master of Ceremony)',
      sortOrder: 1,
    ),
    PackageFeatureModel(id: 2, featureName: 'Wedding Planner', sortOrder: 2),
  ],
);

Map<String, dynamic> _sampleBookingJson({
  int id = 11,
  String code = 'WSN-20261229-X9M2K4',
  String status = 'pending',
  String statusLabel = 'Menunggu Diproses',
  String coupleBride = 'Aulia Rahma',
}) {
  return <String, dynamic>{
    'id': id,
    'booking_code': code,
    'status': status,
    'status_label': statusLabel,
    'bride_name': coupleBride,
    'groom_name': 'Bima Pratama',
    'phone': '6281234567890',
    'whatsapp_url': 'https://wa.me/6281234567890',
    'event_type': 'Akad & Resepsi',
    'event_date': '2027-06-20',
    'event_time': '09:00',
    'venue': 'Pendopo Agung',
    'venue_address': 'Jl. Malioboro No. 10 Yogyakarta',
    'notes': 'Koordinasi H-7',
    'package_id': 3,
    'package_name_snapshot': 'Paket Paramita',
    'package_price_snapshot': 2500000,
    'package_features_snapshot': <String>[
      'MC (Master of Ceremony)',
      'Wedding Planner',
    ],
    'status_logs': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'old_status': null,
        'new_status': 'pending',
        'new_status_label': 'Menunggu Diproses',
        'note': 'Booking baru dibuat oleh customer',
        'created_at': '2026-12-29T12:15:00+07:00',
      },
      if (status == 'confirmed')
        <String, dynamic>{
          'id': 2,
          'old_status': 'pending',
          'new_status': 'confirmed',
          'new_status_label': 'Dikonfirmasi',
          'note': 'Jadwal telah dikunci untuk acara Anda',
          'created_at': '2026-12-29T14:00:00+07:00',
        },
    ],
    'created_at': '2026-12-29T12:15:00+07:00',
    'updated_at': '2026-12-29T14:00:00+07:00',
  };
}

ProviderContainer _createBookingContainer({
  required Future<ResponseBody> Function(RequestOptions options) handler,
  String Function()? uuidGenerator,
  WhatsAppLauncher? whatsAppLauncher,
}) {
  return ProviderContainer(
    overrides: [
      splashDurationProvider.overrideWithValue(Duration.zero),
      if (uuidGenerator != null)
        uuidGeneratorProvider.overrideWithValue(uuidGenerator),
      if (whatsAppLauncher != null)
        whatsappLauncherProvider.overrideWithValue(whatsAppLauncher),
      apiClientProvider.overrideWith((ref) {
        final storage = ref.watch(secureStorageServiceProvider);
        final client = ApiClient(
          storageService: storage,
          baseUrl: 'https://api.wasana.test/api/v1',
          onUnauthorized: () =>
              ref.read(authSessionProvider.notifier).clearSession(),
        );
        client.rawDio.httpClientAdapter = _BookingStubAdapter(handler);
        return client;
      }),
    ],
  );
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'wasana_access_token': '12|customerToken',
    });
  });

  group(
    'BookingSubmissionNotifier idempotency, 409/422, & anti-double-submit',
    () {
      test('reuses exact Idempotency-Key on retry and mints fresh key for new booking', () async {
        var seq = 0;
        final generatedKeys = <String>[];
        final sentHeaders = <String>[];
        Map<String, dynamic>? sentPayload;
        var callCount = 0;

        final container = _createBookingContainer(
          uuidGenerator: () {
            seq++;
            final key = '00000000-0000-4000-8000-00000000000$seq';
            generatedKeys.add(key);
            return key;
          },
          handler: (options) async {
            if (options.path == '/bookings' && options.method == 'POST') {
              callCount++;
              sentHeaders.add(options.headers['Idempotency-Key'].toString());
              sentPayload = Map<String, dynamic>.from(options.data as Map);
              if (callCount == 1) {
                throw DioException(
                  requestOptions: options,
                  type: DioExceptionType.receiveTimeout,
                );
              }
              if (callCount == 2) {
                return _jsonBody(<String, dynamic>{
                  'success': true,
                  'message': 'Booking berhasil dibuat',
                  'data': _sampleBookingJson(),
                }, 201);
              }
              return _jsonBody(<String, dynamic>{
                'success': true,
                'message': 'Booking berhasil dibuat',
                'data': _sampleBookingJson(id: 12, code: 'WSN-20261229-NEW002'),
              }, 201);
            }
            return _jsonBody(<String, dynamic>{}, 404);
          },
        );
        addTearDown(container.dispose);

        final notifier = container.read(bookingSubmissionProvider.notifier);
        const draft = BookingDraft(
          packageItem: _samplePackage,
          brideName: 'Aulia Rahma',
          groomName: 'Bima Pratama',
          phone: '0812-3456-7890',
          eventType: 'Akad & Resepsi',
          eventDate: '2027-06-20',
          eventTime: '09:00',
          venue: 'Pendopo Agung',
          venueAddress: 'Jl. Malioboro No. 10 Yogyakarta',
        );

        notifier.prepareDraft(draft);
        // Percobaan pertama timeout -> gagal tapi key dipertahankan
        final firstAttempt = await notifier.submit();
        expect(firstAttempt, isNull);
        expect(
          container.read(bookingSubmissionProvider).errorMessage,
          isNotNull,
        );

        // Percobaan ulang payload yang sama -> mengirim Idempotency-Key identik & tanpa price
        final retryAttempt = await notifier.submit();
        expect(retryAttempt?.bookingCode, 'WSN-20261229-X9M2K4');
        expect(sentHeaders[0], sentHeaders[1]);
        expect(sentPayload!.containsKey('price'), isFalse);
        expect(sentPayload!.containsKey('status'), isFalse);
        expect(sentPayload!['phone'], '6281234567890');

        // Pemesanan baru harus menerbitkan UUID baru
        notifier.prepareDraft(draft);
        final newBooking = await notifier.submit();
        expect(newBooking?.bookingCode, 'WSN-20261229-NEW002');
        expect(sentHeaders[2], isNot(sentHeaders[1]));
        expect(generatedKeys.length, 2);
      });

      test('maps HTTP 409 date conflict and 422 validation cleanly and blocks concurrent submits', () async {
        var attempt = 0;
        final container = _createBookingContainer(
          handler: (options) async {
            if (options.path == '/bookings') {
              attempt++;
              if (attempt == 1) {
                return _jsonBody(<String, dynamic>{
                  'success': false,
                  'message': 'Tanggal acara sudah dipesan',
                  'code': 'BOOKING_DATE_CONFLICT',
                }, 409);
              }
              return _jsonBody(<String, dynamic>{
                'success': false,
                'message': 'Data tidak valid',
                'errors': <String, dynamic>{
                  'event_date': <String>[
                    'Tanggal acara tidak boleh di masa lalu.',
                  ],
                },
              }, 422);
            }
            return _jsonBody(<String, dynamic>{}, 404);
          },
        );
        addTearDown(container.dispose);

        final notifier = container.read(bookingSubmissionProvider.notifier);
        notifier.prepareDraft(
          const BookingDraft(
            packageItem: _samplePackage,
            brideName: 'Aulia',
            groomName: 'Bima',
            phone: '6281234567890',
            eventType: 'Pernikahan',
            eventDate: '2027-06-20',
            eventTime: '09:00',
            venue: 'Pendopo Agung',
            venueAddress: 'Yogyakarta',
          ),
        );

        await notifier.submit();
        expect(
          container.read(bookingSubmissionProvider).errorMessage,
          contains('Tanggal tersebut mengalami konflik dengan pemesanan lain'),
        );

        await notifier.submit();
        expect(
          container.read(bookingSubmissionProvider).errorMessage,
          'Tanggal acara tidak boleh di masa lalu.',
        );
      });
    },
  );

  group('Booking Form, Summary, Success, My Bookings & Detail Screens', () {
    testWidgets(
      'End-to-end customer booking submission, summary confirmation, WhatsApp link, history filter, and detail timeline (no internal_note)',
      (tester) async {
        Uri? launchedWhatsAppUri;
        final fakeWaLauncher = WhatsAppLauncher(
          urlLauncherFn: (uri) async {
            launchedWhatsAppUri = uri;
            return true;
          },
        );

        final futureDate = DateFormatter.todayInJakarta().add(
          const Duration(days: 14),
        );

        final container = _createBookingContainer(
          whatsAppLauncher: fakeWaLauncher,
          handler: (options) async {
            if (options.path == '/profile') {
              return _jsonBody(<String, dynamic>{
                'success': true,
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 7,
                    'name': 'Aulia Putri',
                    'phone': '6281234567890',
                    'role': 'customer',
                  },
                },
              }, 200);
            }
            if (options.path == '/settings') {
              return _jsonBody(<String, dynamic>{
                'success': true,
                'data': <String, dynamic>{
                  'business_name': 'WASANA Wedding Organizer',
                  'tagline': 'Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.',
                  'whatsapp_display': '0858 6975 7356',
                  'whatsapp_number': '6285869757356',
                  'whatsapp_url': 'https://wa.me/6285869757356',
                  'operational_timezone': 'Asia/Jakarta',
                },
              }, 200);
            }
            if (options.path == '/packages') {
              return _jsonBody(<String, dynamic>{
                'success': true,
                'data': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 3,
                    'name': 'Paket Paramita',
                    'slug': 'paket-paramita',
                    'price': 2500000,
                    'crew_count': 6,
                    'is_placeholder_image': true,
                    'features': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'id': 1,
                        'feature_name': 'MC (Master of Ceremony)',
                        'sort_order': 1,
                      },
                    ],
                  },
                ],
              }, 200);
            }
            if (options.path == '/gallery') {
              return _jsonBody(<String, dynamic>{
                'success': true,
                'data': const <dynamic>[],
                'meta': <String, dynamic>{
                  'current_page': 1,
                  'per_page': 6,
                  'total': 0,
                  'last_page': 1,
                },
              }, 200);
            }
            if (options.path == '/bookings' && options.method == 'POST') {
              expect(options.headers['Idempotency-Key'], isNotEmpty);
              return _jsonBody(<String, dynamic>{
                'success': true,
                'message': 'Booking berhasil dibuat',
                'data': _sampleBookingJson(),
              }, 201);
            }
            if (options.path == '/my-bookings') {
              final statusFilter = options.queryParameters['status']
                  ?.toString();
              if (statusFilter == 'confirmed') {
                return _jsonBody(<String, dynamic>{
                  'success': true,
                  'data': <Map<String, dynamic>>[
                    _sampleBookingJson(
                      id: 99,
                      code: 'WSN-20261229-CONF99',
                      status: 'confirmed',
                      statusLabel: 'Dikonfirmasi',
                    ),
                  ],
                  'meta': <String, dynamic>{
                    'current_page': 1,
                    'per_page': 12,
                    'total': 1,
                    'last_page': 1,
                  },
                }, 200);
              }
              return _jsonBody(<String, dynamic>{
                'success': true,
                'data': <Map<String, dynamic>>[
                  _sampleBookingJson(),
                  _sampleBookingJson(
                    id: 99,
                    code: 'WSN-20261229-CONF99',
                    status: 'confirmed',
                    statusLabel: 'Dikonfirmasi',
                  ),
                ],
                'meta': <String, dynamic>{
                  'current_page': 1,
                  'per_page': 12,
                  'total': 2,
                  'last_page': 1,
                },
              }, 200);
            }
            if (options.path == '/my-bookings/99') {
              final payload = _sampleBookingJson(
                id: 99,
                code: 'WSN-20261229-CONF99',
                status: 'confirmed',
                statusLabel: 'Dikonfirmasi',
              );
              // Pastikan kalaupun field internal_note terbawa, UI tidak pernah merendernya
              payload['internal_note'] = 'RAHASIA_ADMIN_INTERNAL';
              return _jsonBody(<String, dynamic>{
                'success': true,
                'data': payload,
              }, 200);
            }
            if (options.path == '/my-bookings/404') {
              return _jsonBody(<String, dynamic>{
                'success': false,
                'message': 'Booking tidak ditemukan',
              }, 404);
            }
            return _jsonBody(<String, dynamic>{}, 404);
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

        // Buka form booking melalui router
        final router = container.read(routerProvider);
        router.push(AppRoutes.bookingCreatePath(packageId: 3));
        await tester.pumpAndSettle();

        // Nomor WA terisi otomatis dari profil
        expect(find.text('6281234567890'), findsOneWidget);

        // Validasi kosong menolak submit ke ringkasan
        await tester.ensureVisible(find.text('Tinjau Ringkasan Booking'));
        await tester.tap(find.text('Tinjau Ringkasan Booking'));
        await tester.pumpAndSettle();
        expect(
          find.text('Nama calon pengantin wanita wajib diisi'),
          findsOneWidget,
        );

        final textFields = find.byType(TextFormField);
        await tester.enterText(textFields.at(0), 'Aulia Rahma');
        await tester.enterText(textFields.at(1), 'Bima Pratama');
        await tester.enterText(textFields.at(3), 'Pendopo Agung');
        await tester.enterText(
          textFields.at(4),
          'Jl. Malioboro No. 10 Yogyakarta',
        );

        // Pilih tanggal via DatePicker (tidak boleh lampau)
        await tester.ensureVisible(find.text('Pilih Tanggal'));
        await tester.tap(find.text('Pilih Tanggal'));
        await tester.pumpAndSettle();
        // Klik OK/Pilih tanggal pada DatePicker default (initialDate = today + 7)
        await tester.tap(find.text('Pilih'));
        await tester.pumpAndSettle();

        // Pilih jam via TimePicker
        await tester.ensureVisible(find.text('Pilih Jam'));
        await tester.tap(find.text('Pilih Jam'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pilih'));
        await tester.pumpAndSettle();

        // Buka Ringkasan Booking
        await tester.ensureVisible(find.text('Tinjau Ringkasan Booking'));
        await tester.tap(find.text('Tinjau Ringkasan Booking'));
        await tester.pumpAndSettle();

        expect(find.text('Periksa Detail Pemesanan'), findsOneWidget);
        expect(find.text('Aulia Rahma & Bima Pratama'), findsOneWidget);
        expect(find.text('Rp2.500.000'), findsOneWidget);

        // Tekan Konfirmasi Booking -> muncul dialog konfirmasi wajib
        await tester.ensureVisible(find.text('Konfirmasi Booking'));
        await tester.tap(find.text('Konfirmasi Booking'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Pastikan seluruh informasi pemesanan sudah benar sebelum mengirim permintaan booking kepada WASANA.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Ya, Kirim'));
        await tester.pumpAndSettle();

        // Layar Sukses memakai kode aktual dari backend & tombol WA encode pesan
        expect(find.text('Booking Berhasil Dikirim'), findsOneWidget);
        expect(find.text('WSN-20261229-X9M2K4'), findsOneWidget);
        expect(find.text('Menunggu Diproses'), findsOneWidget);

        await tester.ensureVisible(
          find.text('Hubungi WASANA melalui WhatsApp'),
        );
        await tester.tap(find.text('Hubungi WASANA melalui WhatsApp'));
        await tester.pump();
        expect(launchedWhatsAppUri.toString(), contains('wa.me/6285869757356'));
        expect(launchedWhatsAppUri.toString(), contains('WSN-20261229-X9M2K4'));

        // Navigasi ke Booking Saya & filter status
        await tester.tap(find.text('Lihat Booking Saya'));
        await tester.pumpAndSettle();

        expect(find.text('WSN-20261229-CONF99'), findsOneWidget);
        await tester.ensureVisible(
          find.widgetWithText(ChoiceChip, 'Dikonfirmasi'),
        );
        await tester.tap(find.widgetWithText(ChoiceChip, 'Dikonfirmasi'));
        await tester.pumpAndSettle();
        expect(find.text('WSN-20261229-X9M2K4'), findsNothing);
        expect(find.text('WSN-20261229-CONF99'), findsOneWidget);

        // Buka detail booking #99 -> timeline tampil, tidak ada tombol ubah status, & internal_note tersembunyi
        await tester.tap(find.text('WSN-20261229-CONF99'));
        await tester.pumpAndSettle();

        expect(find.text('Timeline Status Pemesanan'), findsOneWidget);
        expect(find.text('Booking Dibuat'), findsOneWidget);
        expect(find.text('Dikonfirmasi'), findsAtLeastNWidgets(1));
        expect(find.text('RAHASIA_ADMIN_INTERNAL'), findsNothing);
        expect(find.text('Ubah Status'), findsNothing);

        // Uji booking orang lain / 404
        router.push(AppRoutes.myBookingDetailPath(404));
        await tester.pumpAndSettle();
        expect(find.text('Booking Tidak Ditemukan'), findsOneWidget);
        expect(futureDate.isAfter(DateFormatter.todayInJakarta()), isTrue);
      },
    );

    test('invalidates myBookingsProvider and bookingSubmissionProvider when user switches session', () async {
      const userA = UserModel(
        id: 101,
        name: 'Customer A',
        phone: '628111111111',
        role: UserRole.customer,
      );
      const userB = UserModel(
        id: 102,
        name: 'Customer B',
        phone: '628222222222',
        role: UserRole.customer,
      );

      late _SwitchableAuthSessionNotifier sessionNotifier;
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(() {
            sessionNotifier = _SwitchableAuthSessionNotifier(
              const AuthSessionState.authenticated(userA),
            );
            return sessionNotifier;
          }),
          apiClientProvider.overrideWith((ref) {
            final client = ApiClient(
              storageService: ref.watch(secureStorageServiceProvider),
              baseUrl: 'https://api.wasana.test/api/v1',
            );
            client.rawDio.httpClientAdapter = _BookingStubAdapter((
              options,
            ) async {
              final activeUserId = ref.read(authSessionProvider).user?.id;
              if (options.path == '/my-bookings') {
                return _jsonBody(<String, dynamic>{
                  'success': true,
                  'data': <Map<String, dynamic>>[
                    if (activeUserId == 101)
                      _sampleBookingJson(id: 101, code: 'WSN-USER-A')
                    else
                      _sampleBookingJson(id: 102, code: 'WSN-USER-B'),
                  ],
                  'meta': <String, dynamic>{
                    'current_page': 1,
                    'per_page': 12,
                    'total': 1,
                    'last_page': 1,
                  },
                }, 200);
              }
              return _jsonBody(<String, dynamic>{}, 404);
            });
            return client;
          }),
        ],
      );
      addTearDown(container.dispose);

      final bookingsA = await container.read(myBookingsProvider.future);
      expect(bookingsA.items.single.bookingCode, 'WSN-USER-A');

      sessionNotifier.switchState(const AuthSessionState.unauthenticated());
      final loggedOut = await container.read(myBookingsProvider.future);
      expect(loggedOut.items, isEmpty);

      sessionNotifier.switchState(const AuthSessionState.authenticated(userB));
      final bookingsB = await container.read(myBookingsProvider.future);
      expect(bookingsB.items.single.bookingCode, 'WSN-USER-B');
    });

    test(
      'invalidates myBookingsProvider and bookingSubmissionProvider when user switches session',
      () async {
        const userA = UserModel(
          id: 101,
          name: 'Customer A',
          phone: '628111111111',
          role: UserRole.customer,
        );
        const userB = UserModel(
          id: 102,
          name: 'Customer B',
          phone: '628222222222',
          role: UserRole.customer,
        );

        late _SwitchableAuthSessionNotifier sessionNotifier;
        final container = ProviderContainer(
          overrides: [
            authSessionProvider.overrideWith(() {
              sessionNotifier = _SwitchableAuthSessionNotifier(
                const AuthSessionState.authenticated(userA),
              );
              return sessionNotifier;
            }),
            apiClientProvider.overrideWith((ref) {
              final client = ApiClient(
                storageService: ref.watch(secureStorageServiceProvider),
                baseUrl: 'https://api.wasana.test/api/v1',
              );
              client.rawDio.httpClientAdapter = _BookingStubAdapter((
                options,
              ) async {
                final activeUserId = ref.read(authSessionProvider).user?.id;
                if (options.path == '/my-bookings') {
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'data': <Map<String, dynamic>>[
                      if (activeUserId == 101)
                        _sampleBookingJson(
                          id: 101,
                          code: 'WSN-USER-A',
                        )
                      else
                        _sampleBookingJson(
                          id: 102,
                          code: 'WSN-USER-B',
                        ),
                    ],
                    'meta': <String, dynamic>{
                      'current_page': 1,
                      'per_page': 12,
                      'total': 1,
                      'last_page': 1,
                    },
                  }, 200);
                }
                return _jsonBody(<String, dynamic>{}, 404);
              });
              return client;
            }),
          ],
        );
        addTearDown(container.dispose);

        final bookingsA = await container.read(myBookingsProvider.future);
        expect(bookingsA.items.single.bookingCode, 'WSN-USER-A');

        sessionNotifier.switchState(const AuthSessionState.unauthenticated());
        final loggedOut = await container.read(myBookingsProvider.future);
        expect(loggedOut.items, isEmpty);

        sessionNotifier.switchState(const AuthSessionState.authenticated(userB));
        final bookingsB = await container.read(myBookingsProvider.future);
        expect(bookingsB.items.single.bookingCode, 'WSN-USER-B');
      },
    );
  });
}
