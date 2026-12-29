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
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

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

ResponseBody _json(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

Map<String, dynamic> _settingsJson() => <String, dynamic>{
  'business_name': 'WASANA Wedding Organizer',
  'tagline': 'Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.',
  'description': 'Pendamping pernikahan hangat dan terstruktur.',
  'logo_url': null,
  'is_logo_placeholder': true,
  'whatsapp_display': '0858 6975 7356',
  'whatsapp_number': '6285869757356',
  'whatsapp_url': 'https://wa.me/6285869757356',
  'instagram': '@wasana.wo',
  'operational_timezone': 'Asia/Jakarta',
};

List<Map<String, dynamic>> _packagesJson() => <Map<String, dynamic>>[
  <String, dynamic>{
    'id': 1,
    'name': 'Paket Aruna',
    'slug': 'paket-aruna',
    'description': 'Paket inti acara akad dan resepsi.',
    'price': 1500000,
    'crew_count': 4,
    'image_url': null,
    'is_placeholder_image': true,
    'features': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'feature_name': 'MC (Master of Ceremony)',
        'sort_order': 1,
      },
      <String, dynamic>{'id': 2, 'feature_name': 'Qori', 'sort_order': 2},
      <String, dynamic>{
        'id': 3,
        'feature_name': 'Wedding Content Creator (WCC)',
        'sort_order': 3,
      },
      <String, dynamic>{
        'id': 4,
        'feature_name': 'Wedding Planner',
        'sort_order': 4,
      },
    ],
  },
  <String, dynamic>{
    'id': 2,
    'name': 'Paket Maheswara',
    'slug': 'paket-maheswara',
    'description': 'Koordinasi lengkap 5 crew.',
    'price': 2000000,
    'crew_count': 5,
    'image_url': null,
    'is_placeholder_image': true,
    'features': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 5,
        'feature_name': 'MC (Master of Ceremony)',
        'sort_order': 1,
      },
    ],
  },
  <String, dynamic>{
    'id': 3,
    'name': 'Paket Paramita',
    'slug': 'paket-paramita',
    'description': 'Pendampingan 1 bulan penuh dengan 6 crew.',
    'price': 2500000,
    'crew_count': 6,
    'image_url': null,
    'is_placeholder_image': true,
    'features': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 6,
        'feature_name': 'Pendampingan persiapan selama 1 bulan',
        'sort_order': 1,
      },
    ],
  },
];

ProviderContainer _createPublicContainer(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  return ProviderContainer(
    overrides: [
      splashDurationProvider.overrideWithValue(Duration.zero),
      apiClientProvider.overrideWith((ref) {
        final storage = ref.watch(secureStorageServiceProvider);
        final client = ApiClient(
          storageService: storage,
          baseUrl: 'https://api.wasana.test/api/v1',
          onUnauthorized: () =>
              ref.read(authSessionProvider.notifier).clearSession(),
        );
        client.rawDio.httpClientAdapter = _StubAdapter(handler);
        return client;
      }),
    ],
  );
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('Home, Packages, and Gallery API integration', () {
    testWidgets(
      'Home handles error state, retries cleanly, and renders settings, packages, and gallery',
      (tester) async {
        var failFirstSettings = true;
        final container = _createPublicContainer((options) async {
          if (options.path == '/settings') {
            if (failFirstSettings) {
              failFirstSettings = false;
              return _json(<String, dynamic>{
                'success': false,
                'message': 'Server sibuk',
              }, 500);
            }
            return _json(<String, dynamic>{
              'success': true,
              'data': _settingsJson(),
            }, 200);
          }
          if (options.path == '/packages') {
            return _json(<String, dynamic>{
              'success': true,
              'data': _packagesJson(),
            }, 200);
          }
          if (options.path == '/gallery') {
            return _json(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 1,
                  'title': '[Placeholder] Momen Akad',
                  'category': 'Akad',
                  'image_url': null,
                  'is_placeholder': true,
                  'placeholder_note': 'Placeholder aset resmi.',
                },
              ],
              'meta': <String, dynamic>{
                'current_page': 1,
                'per_page': 12,
                'total': 1,
                'last_page': 1,
              },
            }, 200);
          }
          return _json(<String, dynamic>{}, 404);
        });
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const WasanaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Jelajahi Layanan WASANA'));
        await tester.pumpAndSettle();

        // Error state + Retry button works
        expect(find.text('Coba Lagi'), findsOneWidget);
        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();

        expect(
          find.text('Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.'),
          findsOneWidget,
        );
        expect(find.text('Paket Aruna'), findsOneWidget);
        expect(find.text('Mulai dari Rp1.500.000'), findsOneWidget);
        expect(find.text('[Placeholder] Momen Akad'), findsOneWidget);
        expect(find.text('Instagram: @wasana.wo'), findsOneWidget);
      },
    );

    testWidgets(
      'Home displays empty state when API returns empty packages and gallery',
      (tester) async {
        final container = _createPublicContainer((options) async {
          if (options.path == '/settings') {
            return _json(<String, dynamic>{
              'success': true,
              'data': _settingsJson(),
            }, 200);
          }
          if (options.path == '/packages') {
            return _json(<String, dynamic>{
              'success': true,
              'data': const <dynamic>[],
            }, 200);
          }
          if (options.path == '/gallery') {
            return _json(<String, dynamic>{
              'success': true,
              'data': const <dynamic>[],
              'meta': <String, dynamic>{
                'current_page': 1,
                'per_page': 12,
                'total': 0,
                'last_page': 1,
              },
            }, 200);
          }
          return _json(<String, dynamic>{}, 404);
        });
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const WasanaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Jelajahi Layanan WASANA'));
        await tester.pumpAndSettle();

        expect(find.text('Belum Ada Paket Aktif'), findsOneWidget);
        expect(find.text('Galeri Belum Tersedia'), findsOneWidget);
      },
    );

    testWidgets(
      'PackageList, PackageDetail (all features & 404 inactive handling), and Gallery filter/pagination work',
      (tester) async {
        final container = _createPublicContainer((options) async {
          if (options.path == '/settings') {
            return _json(<String, dynamic>{
              'success': true,
              'data': _settingsJson(),
            }, 200);
          }
          if (options.path == '/packages') {
            return _json(<String, dynamic>{
              'success': true,
              'data': _packagesJson(),
            }, 200);
          }
          if (options.path == '/packages/1') {
            return _json(<String, dynamic>{
              'success': true,
              'data': _packagesJson().first,
            }, 200);
          }
          if (options.path == '/packages/2') {
            return _json(<String, dynamic>{
              'success': false,
              'message': 'Paket tidak ditemukan',
            }, 404);
          }
          if (options.path == '/gallery') {
            final category = options.queryParameters['category']?.toString();
            final page =
                int.tryParse(
                  options.queryParameters['page']?.toString() ?? '1',
                ) ??
                1;
            if (category == 'Resepsi') {
              return _json(<String, dynamic>{
                'success': true,
                'data': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 20,
                    'title': '[Placeholder] Resepsi Elegan',
                    'category': 'Resepsi',
                    'image_url': null,
                    'is_placeholder': true,
                  },
                ],
                'meta': <String, dynamic>{
                  'current_page': 1,
                  'per_page': 12,
                  'total': 1,
                  'last_page': 1,
                },
              }, 200);
            }
            return _json(<String, dynamic>{
              'success': true,
              'data': page == 1
                  ? <Map<String, dynamic>>[
                      <String, dynamic>{
                        'id': 10,
                        'title': '[Placeholder] Akad Khidmat',
                        'category': 'Akad',
                        'image_url': null,
                        'is_placeholder': true,
                      },
                      <String, dynamic>{
                        'id': 20,
                        'title': '[Placeholder] Resepsi Elegan',
                        'category': 'Resepsi',
                        'image_url': null,
                        'is_placeholder': true,
                      },
                    ]
                  : <Map<String, dynamic>>[
                      <String, dynamic>{
                        'id': 30,
                        'title': '[Placeholder] Dokumentasi Lanjutan',
                        'category': 'Akad',
                        'image_url': null,
                        'is_placeholder': true,
                      },
                    ],
              'meta': <String, dynamic>{
                'current_page': page,
                'per_page': 12,
                'total': 3,
                'last_page': 2,
              },
            }, 200);
          }
          return _json(<String, dynamic>{}, 404);
        });
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const WasanaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Jelajahi Layanan WASANA'));
        await tester.pumpAndSettle();

        // Buka Galeri lengkap
        await tester.ensureVisible(find.text('Lihat Semua').last);
        await tester.tap(find.text('Lihat Semua').last);
        await tester.pumpAndSettle();

        expect(find.text('Galeri WASANA'), findsOneWidget);
        expect(find.text('[Placeholder] Akad Khidmat'), findsOneWidget);
        expect(find.text('Muat Lebih Banyak'), findsOneWidget);

        await tester.ensureVisible(find.text('Muat Lebih Banyak'));
        await tester.tap(find.text('Muat Lebih Banyak'));
        await tester.pumpAndSettle();
        expect(find.text('[Placeholder] Dokumentasi Lanjutan'), findsOneWidget);

        await tester.tap(find.widgetWithText(ChoiceChip, 'Resepsi'));
        await tester.pumpAndSettle();
        expect(find.text('[Placeholder] Resepsi Elegan'), findsOneWidget);
        expect(find.text('[Placeholder] Akad Khidmat'), findsNothing);

        // Kembali ke Home lalu tab Paket
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Paket'));
        await tester.pumpAndSettle();

        expect(find.text('Paket Aruna'), findsOneWidget);
        expect(find.text('Mulai dari Rp1.500.000'), findsOneWidget);
        expect(find.text('Paket Maheswara'), findsOneWidget);
        expect(find.text('Mulai dari Rp2.000.000'), findsOneWidget);

        await tester.scrollUntilVisible(find.text('Paket Paramita'), 250);
        expect(find.text('Paket Paramita'), findsOneWidget);

        // Kembali ke atas untuk menekan tombol Booking pada kartu pertama
        await tester.scrollUntilVisible(
          find.text('Paket Aruna'),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Booking').first);
        await tester.tap(find.text('Booking').first);
        await tester.pumpAndSettle();
        expect(find.text('Selamat Datang Kembali'), findsOneWidget);

        await tester.tap(find.byTooltip('Kembali ke Beranda'));
        await tester.pumpAndSettle();

        // Detail paket #1 menampilkan seluruh 4 fasilitas
        await tester.ensureVisible(find.text('Lihat Detail').first);
        await tester.tap(find.text('Lihat Detail').first);
        await tester.pumpAndSettle();
        expect(find.text('Wedding Planner'), findsOneWidget);
        expect(find.text('Booking Paket Ini'), findsOneWidget);

        // Kembali & uji paket nonaktif/404 (#2)
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Lihat Detail').at(1));
        await tester.tap(find.text('Lihat Detail').at(1));
        await tester.pumpAndSettle();
        expect(find.text('Paket Tidak Tersedia'), findsOneWidget);
        expect(find.text('Booking Paket Ini'), findsNothing);
      },
    );
  });
}
