import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/core/network/api_client.dart';
import 'package:wasana_mobile/core/theme/app_theme.dart';
import 'package:wasana_mobile/core/utils/whatsapp_launcher.dart';
import 'package:wasana_mobile/features/admin/bookings/presentation/admin_booking_detail_screen.dart';
import 'package:wasana_mobile/features/admin/bookings/presentation/admin_bookings_screen.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/shared/models/booking_status.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _AdminBookingStubAdapter implements HttpClientAdapter {
  _AdminBookingStubAdapter(this.handler);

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

Map<String, dynamic> _bookingPayload({
  int id = 11,
  String code = 'WSN-20261229-A1B2C3',
  String status = 'pending',
  String statusLabel = 'Menunggu Diproses',
  String brideName = 'Aulia Rahma',
  String groomName = 'Bima Pratama',
  String packageName = 'Paket Paramita',
  int packagePrice = 2500000,
  String? internalNote = 'Sudah konfirmasi vendor dekorasi',
}) {
  return <String, dynamic>{
    'id': id,
    'booking_code': code,
    'status': status,
    'status_label': statusLabel,
    'bride_name': brideName,
    'groom_name': groomName,
    'phone': '6281234567890',
    'whatsapp_url': 'https://wa.me/6281234567890',
    'event_type': 'Akad & Resepsi',
    'event_date': '2027-06-20',
    'event_time': '09:00',
    'venue': 'Pendopo Agung',
    'venue_address': 'Jl. Malioboro No. 10 Yogyakarta',
    'notes': 'Mohon disiapkan bubble guns tambahan',
    'internal_note': internalNote,
    'package_id': 3,
    'package_name_snapshot': packageName,
    'package_price_snapshot': packagePrice,
    'package_crew_count_snapshot': 6,
    'package_features_snapshot': <String>[
      'MC (Master of Ceremony)',
      'Wedding Planner',
      'Gratis bubble guns',
    ],
    'customer': <String, dynamic>{
      'id': 5,
      'name': 'Aulia Putri',
      'phone': '6281234567890',
      'email': 'aulia@example.com',
    },
    'status_logs': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'old_status': null,
        'new_status': 'pending',
        'new_status_label': 'Menunggu Diproses',
        'note': 'Booking baru dibuat oleh customer',
        'changed_by_name': 'Aulia Putri',
        'changed_by_role': 'customer',
        'created_at': '2026-12-29T12:15:00+07:00',
      },
      if (status != 'pending')
        <String, dynamic>{
          'id': 2,
          'old_status': 'pending',
          'new_status': status,
          'new_status_label': statusLabel,
          'note': 'Jadwal dicek admin',
          'changed_by_name': 'Admin WASANA',
          'changed_by_role': 'admin',
          'created_at': '2026-12-29T13:30:00+07:00',
        },
    ],
    'created_at': '2026-12-29T12:15:00+07:00',
    'updated_at': '2026-12-29T13:30:00+07:00',
  };
}

class _StubAdminSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => const AuthSessionState.authenticated(
    UserModel(
      id: 2,
      name: 'Admin WASANA',
      phone: '6285869757356',
      role: UserRole.admin,
    ),
  );
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'wasana_access_token': '10|adminToken',
    });
  });

  group('BookingStatus backend transition rules', () {
    test('enforces allowed status transitions and terminal lock', () {
      expect(
        BookingStatus.pending.allowedTransitions,
        containsAll(<BookingStatus>[
          BookingStatus.contacted,
          BookingStatus.negotiation,
          BookingStatus.waitingConfirmation,
          BookingStatus.confirmed,
          BookingStatus.cancelled,
        ]),
      );
      expect(
        BookingStatus.pending.canTransitionTo(BookingStatus.completed),
        isFalse,
      );
      expect(
        BookingStatus.confirmed.allowedTransitions,
        equals(const <BookingStatus>[
          BookingStatus.completed,
          BookingStatus.cancelled,
        ]),
      );
      expect(BookingStatus.completed.allowedTransitions, isEmpty);
      expect(BookingStatus.cancelled.allowedTransitions, isEmpty);
      expect(BookingStatus.completed.isTerminal, isTrue);
      expect(BookingStatus.cancelled.isTerminal, isTrue);
    });
  });

  group('AdminBookingsScreen list, search, filter, & pagination', () {
    testWidgets(
      'fetches paginated bookings, applies debounced search, status filter, & loads page 2',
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
                client.rawDio.httpClientAdapter = _AdminBookingStubAdapter((
                  options,
                ) async {
                  requests.add(
                    Map<String, dynamic>.from(options.queryParameters),
                  );
                  final page = options.queryParameters['page'] ?? 1;
                  final statusFilter = options.queryParameters['status'];
                  final search = options.queryParameters['search'];

                  if (search == 'TIDAKADA') {
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'OK',
                      'data': <Map<String, dynamic>>[],
                      'meta': <String, dynamic>{
                        'current_page': 1,
                        'last_page': 1,
                        'per_page': 15,
                        'total': 0,
                      },
                    }, 200);
                  }

                  if (page == 2) {
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'OK',
                      'data': <Map<String, dynamic>>[
                        _bookingPayload(
                          id: 12,
                          code: 'WSN-20261230-PAGE02',
                          brideName: 'Clara',
                          groomName: 'Dian',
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
                    'data': <Map<String, dynamic>>[
                      _bookingPayload(
                        id: 11,
                        code: 'WSN-20261229-A1B2C3',
                        status: statusFilter?.toString() ?? 'pending',
                        statusLabel: statusFilter == 'confirmed'
                            ? 'Dikonfirmasi'
                            : 'Menunggu Diproses',
                      ),
                    ],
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
              home: const AdminBookingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('WSN-20261229-A1B2C3'), findsOneWidget);
        expect(find.text('Aulia Rahma & Bima Pratama'), findsOneWidget);
        expect(find.text('Rp2.500.000'), findsOneWidget);
        expect(find.text('Muat Lebih Banyak'), findsOneWidget);

        // Pagination
        await tester.ensureVisible(find.text('Muat Lebih Banyak'));
        await tester.tap(find.text('Muat Lebih Banyak'));
        await tester.pumpAndSettle();

        expect(find.text('WSN-20261230-PAGE02'), findsOneWidget);
        expect(find.text('Clara & Dian'), findsOneWidget);

        // Status filter chip
        await tester.ensureVisible(
          find.widgetWithText(ChoiceChip, 'Dikonfirmasi'),
        );
        await tester.tap(find.widgetWithText(ChoiceChip, 'Dikonfirmasi'));
        await tester.pumpAndSettle();
        expect(requests.last['status'], 'confirmed');

        // Debounced search resulting in empty state
        await tester.enterText(find.byType(TextFormField), 'TIDAKADA');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(requests.last['search'], 'TIDAKADA');
        expect(find.text('Booking Tidak Ditemukan'), findsOneWidget);
      },
    );
  });

  group('AdminBookingDetailScreen & Status Transitions & Conflict 409', () {
    testWidgets(
      'displays snapshot price/features, admin internal note, & triggers WhatsApp on tap',
      (tester) async {
        Uri? launchedUri;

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
                client.rawDio.httpClientAdapter = _AdminBookingStubAdapter((
                  options,
                ) async {
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': _bookingPayload(
                      packagePrice: 2500000,
                      internalNote: 'Catatan khusus internal admin',
                    ),
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: const AdminBookingDetailScreen(bookingId: '11'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('WSN-20261229-A1B2C3'), findsOneWidget);
        expect(find.text('Paket Paramita'), findsOneWidget);
        expect(find.text('Rp2.500.000'), findsOneWidget);
        expect(find.text('6 orang'), findsOneWidget);
        expect(find.text('Gratis bubble guns'), findsOneWidget);
        expect(find.text('Catatan khusus internal admin'), findsOneWidget);

        // Ensure WhatsApp was NOT automatically triggered before tap
        expect(launchedUri, isNull);

        await tester.tap(find.text('Hubungi Pengantin'));
        await tester.pumpAndSettle();

        expect(launchedUri, isNotNull);
        expect(launchedUri!.host, 'wa.me');
        expect(launchedUri!.path, '/6281234567890');
        expect(
          Uri.decodeQueryComponent(launchedUri!.queryParameters['text'] ?? ''),
          contains('WSN-20261229-A1B2C3'),
        );
      },
    );

    testWidgets(
      'shows exact 409 date conflict message and preserves status when confirmation collides',
      (tester) async {
        Map<String, dynamic>? capturedPatchBody;
        var currentStatus = 'pending';
        var currentStatusLabel = 'Menunggu Diproses';

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
              apiClientProvider.overrideWith((ref) {
                final client = ApiClient(
                  storageService: ref.watch(secureStorageServiceProvider),
                  baseUrl: 'https://api.wasana.test/api/v1',
                );
                client.rawDio.httpClientAdapter = _AdminBookingStubAdapter((
                  options,
                ) async {
                  if (options.method == 'PATCH' &&
                      options.path == '/admin/bookings/11/status') {
                    capturedPatchBody = Map<String, dynamic>.from(
                      options.data as Map,
                    );
                    if (capturedPatchBody!['status'] == 'confirmed') {
                      return _jsonBody(<String, dynamic>{
                        'success': false,
                        'message': 'Tanggal acara sudah memiliki booking terkonfirmasi.',
                        'code': 'BOOKING_DATE_CONFLICT',
                      }, 409);
                    }
                    currentStatus = capturedPatchBody!['status'].toString();
                    currentStatusLabel = BookingStatus.fromApiValue(
                      currentStatus,
                    ).label;
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'Status booking diperbarui',
                      'data': _bookingPayload(
                        status: currentStatus,
                        statusLabel: currentStatusLabel,
                        internalNote: capturedPatchBody!['internal_note']
                            ?.toString(),
                      ),
                    }, 200);
                  }

                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': _bookingPayload(
                      status: currentStatus,
                      statusLabel: currentStatusLabel,
                    ),
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: const AdminBookingDetailScreen(bookingId: '11'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ubah Status & Catatan Internal'));
        await tester.pumpAndSettle();

        // Select 'Dikonfirmasi' in dropdown
        await tester.tap(find.byType(DropdownButtonFormField<BookingStatus>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dikonfirmasi').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Konfirmasi'));
        await tester.pumpAndSettle();

        expect(capturedPatchBody?['status'], 'confirmed');
        expect(
          find.text(
            'Tanggal acara sudah digunakan oleh booking lain. Silakan periksa kalender pemesanan.',
          ),
          findsOneWidget,
        );

        // Now switch to 'Sudah Dihubungi' and save successfully
        await tester.tap(find.byType(DropdownButtonFormField<BookingStatus>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sudah Dihubungi').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Konfirmasi'));
        await tester.pumpAndSettle();

        expect(capturedPatchBody?['status'], 'contacted');
        expect(find.text('Sudah Dihubungi'), findsWidgets);
      },
    );

    testWidgets(
      'requires cancel reason when cancelling confirmed booking and prevents editing terminal status',
      (tester) async {
        var currentStatus = 'confirmed';
        var currentStatusLabel = 'Dikonfirmasi';
        var patchCalls = 0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
              apiClientProvider.overrideWith((ref) {
                final client = ApiClient(
                  storageService: ref.watch(secureStorageServiceProvider),
                  baseUrl: 'https://api.wasana.test/api/v1',
                );
                client.rawDio.httpClientAdapter = _AdminBookingStubAdapter((
                  options,
                ) async {
                  if (options.method == 'PATCH') {
                    patchCalls++;
                    final body = Map<String, dynamic>.from(options.data as Map);
                    currentStatus = body['status'].toString();
                    currentStatusLabel = BookingStatus.fromApiValue(
                      currentStatus,
                    ).label;
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'OK',
                      'data': _bookingPayload(
                        status: currentStatus,
                        statusLabel: currentStatusLabel,
                      ),
                    }, 200);
                  }
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': _bookingPayload(
                      status: currentStatus,
                      statusLabel: currentStatusLabel,
                    ),
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: const AdminBookingDetailScreen(bookingId: '11'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ubah Status & Catatan Internal'));
        await tester.pumpAndSettle();

        // Pick 'Dibatalkan' without filling reason
        await tester.tap(find.byType(DropdownButtonFormField<BookingStatus>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dibatalkan').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Konfirmasi'));
        await tester.pumpAndSettle();

        expect(patchCalls, 0);
        expect(
          find.text('Alasan pembatalan wajib diisi untuk status Dikonfirmasi'),
          findsOneWidget,
        );

        // Provide cancel reason and submit
        await tester.enterText(
          find.byType(TextFormField).first,
          'Pengantin menunda acara',
        );
        await tester.tap(find.text('Konfirmasi'));
        await tester.pumpAndSettle();

        expect(patchCalls, 1);
        expect(find.text('Status Final (Dibatalkan)'), findsOneWidget);
      },
    );
  });
}
