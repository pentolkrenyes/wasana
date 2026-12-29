import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/core/network/api_client.dart';
import 'package:wasana_mobile/core/theme/app_theme.dart';
import 'package:wasana_mobile/features/admin/packages/data/package_image_picker_service.dart';
import 'package:wasana_mobile/features/admin/packages/presentation/admin_package_detail_screen.dart';
import 'package:wasana_mobile/features/admin/packages/presentation/admin_package_form_screen.dart';
import 'package:wasana_mobile/features/admin/packages/presentation/admin_package_providers.dart';
import 'package:wasana_mobile/features/admin/packages/presentation/admin_packages_screen.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

class _AdminPackageStubAdapter implements HttpClientAdapter {
  _AdminPackageStubAdapter(this.handler);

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

class _FakePickedXFile extends Fake implements XFile {
  _FakePickedXFile({
    required this.bytes,
    required this.fileName,
    required this.fileMimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String fileMimeType;

  @override
  String get name => fileName;

  @override
  String get path => fileName;

  @override
  String? get mimeType => fileMimeType;

  @override
  Future<Uint8List> readAsBytes() async => bytes;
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

// 1x1 valid transparent PNG bytes so Image.memory renders cleanly in widget tests.
final Uint8List _validPngBytes = Uint8List.fromList(<int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

Map<String, dynamic> _packagePayload({
  int id = 1,
  String name = 'Paket Aruna',
  String slug = 'paket-aruna',
  int price = 1500000,
  int crewCount = 4,
  bool isActive = true,
  int bookingsCount = 2,
  List<String> features = const <String>[
    'MC (Master of Ceremony)',
    'Wedding Planner',
  ],
}) {
  return <String, dynamic>{
    'id': id,
    'name': name,
    'slug': slug,
    'description': 'Paket intimate untuk momen pernikahan berkesan.',
    'price': price,
    'crew_count': crewCount,
    'image_url': null,
    'is_placeholder_image': true,
    'is_active': isActive,
    'bookings_count': bookingsCount,
    'features': features
        .asMap()
        .entries
        .map(
          (entry) => <String, dynamic>{
            'id': entry.key + 1,
            'feature_name': entry.value,
            'sort_order': entry.key + 1,
          },
        )
        .toList(growable: false),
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

  group('PackageImageValidator', () {
    test('accepts JPEG, PNG, and WebP within 5 MB', () {
      expect(
        PackageImageValidator.validate(
          fileName: 'aruna.jpg',
          byteLength: 1024,
          mimeType: 'image/jpeg',
        ).isValid,
        isTrue,
      );
      expect(
        PackageImageValidator.validate(
          fileName: 'maheswara.png',
          byteLength: 2048,
          mimeType: 'image/png',
        ).isValid,
        isTrue,
      );
      expect(
        PackageImageValidator.validate(
          fileName: 'paramita.webp',
          byteLength: 4096,
          mimeType: 'image/webp',
        ).isValid,
        isTrue,
      );
    });

    test('rejects invalid MIME/extension and > 5 MB sizes', () {
      final invalidMime = PackageImageValidator.validate(
        fileName: 'dokumen.pdf',
        byteLength: 1024,
        mimeType: 'application/pdf',
      );
      expect(invalidMime.isValid, isFalse);

      final oversize = PackageImageValidator.validate(
        fileName: 'besar.png',
        byteLength: PackageImageValidator.maxFileSizeBytes + 1,
        mimeType: 'image/png',
      );
      expect(oversize.isValid, isFalse);
      expect(oversize.errorMessage, contains('5 MB'));
    });
  });

  group('AdminPackagesScreen & AdminPackageDetailScreen', () {
    testWidgets(
      'displays backend packages with Rupiah formatting, filters active status, & archives via confirmation dialog',
      (tester) async {
        var arunaActive = true;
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
                client.rawDio.httpClientAdapter = _AdminPackageStubAdapter((
                  options,
                ) async {
                  if (options.method == 'DELETE' &&
                      options.path == '/admin/packages/1') {
                    arunaActive = false;
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'Paket berhasil dinonaktifkan.',
                      'data': _packagePayload(isActive: false),
                    }, 200);
                  }
                  if (options.method == 'GET' &&
                      options.path == '/admin/packages') {
                    requests.add(
                      Map<String, dynamic>.from(options.queryParameters),
                    );
                    final filterActive = options.queryParameters['is_active'];
                    final items = <Map<String, dynamic>>[
                      if (filterActive == null ||
                          (filterActive == '1' && arunaActive) ||
                          (filterActive == '0' && !arunaActive))
                        _packagePayload(isActive: arunaActive),
                      if (filterActive == null || filterActive == '1')
                        _packagePayload(
                          id: 2,
                          name: 'Paket Maheswara',
                          slug: 'paket-maheswara',
                          price: 2000000,
                          crewCount: 5,
                        ),
                    ];
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'OK',
                      'data': items,
                      'meta': <String, dynamic>{
                        'current_page': 1,
                        'last_page': 1,
                        'per_page': 15,
                        'total': items.length,
                      },
                    }, 200);
                  }
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': _packagePayload(isActive: arunaActive),
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: const AdminPackagesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Paket Aruna'), findsOneWidget);
        expect(find.text('Rp1.500.000'), findsOneWidget);
        expect(find.text('4 Crew'), findsOneWidget);
        expect(find.text('Paket Maheswara'), findsOneWidget);
        expect(find.text('Rp2.000.000'), findsOneWidget);
        expect(find.text('Placeholder'), findsWidgets);

        // Archive Aruna via confirmation dialog
        await tester.tap(find.text('Nonaktifkan').first);
        await tester.pumpAndSettle();

        expect(find.text('Nonaktifkan / Arsipkan Paket'), findsOneWidget);
        expect(
          find.textContaining('Snapshot paket dan harga pada booking lama'),
          findsOneWidget,
        );

        await tester.tap(find.text('Ya, Nonaktifkan'));
        await tester.pumpAndSettle();

        expect(arunaActive, isFalse);
        expect(find.text('Paket berhasil dinonaktifkan.'), findsOneWidget);
        expect(find.text('Nonaktif'), findsWidgets);

        // Filter Nonaktif only
        await tester.tap(find.widgetWithText(ChoiceChip, 'Nonaktif'));
        await tester.pumpAndSettle();
        expect(requests.last['is_active'], '0');
      },
    );

    testWidgets(
      'AdminPackageDetailScreen renders ordered facilities & booking snapshot protection notice',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
              apiClientProvider.overrideWith((ref) {
                final client = ApiClient(
                  storageService: ref.watch(secureStorageServiceProvider),
                  baseUrl: 'https://api.wasana.test/api/v1',
                );
                client.rawDio.httpClientAdapter = _AdminPackageStubAdapter((
                  options,
                ) async {
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': _packagePayload(
                      name: 'Paket Paramita',
                      price: 2500000,
                      crewCount: 6,
                      features: const <String>[
                        'MC (Master of Ceremony)',
                        'Pelepasan balon',
                        'Gratis bubble guns',
                      ],
                    ),
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: const AdminPackageDetailScreen(packageId: '3'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Paket Paramita'), findsOneWidget);
        expect(find.text('Rp2.500.000'), findsOneWidget);
        expect(find.text('6 Crew'), findsOneWidget);
        expect(find.text('Pelepasan balon'), findsOneWidget);
        expect(find.text('Gratis bubble guns'), findsOneWidget);
        expect(
          find.textContaining('tidak memengaruhi snapshot harga dan fasilitas'),
          findsOneWidget,
        );
      },
    );
  });

  group(
    'AdminPackageFormScreen Create, Edit, Facilities Reorder, & Image Upload',
    () {
      testWidgets(
        'creates package with integer price, dynamic reordered features, and multipart image upload',
        (tester) async {
          RequestOptions? capturedPost;

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
                adminPackageImagePickerProvider.overrideWithValue(
                  AdminImagePickerService(
                    galleryPicker: () async => _FakePickedXFile(
                      bytes: _validPngBytes,
                      fileName: 'aruna_cover.png',
                      fileMimeType: 'image/png',
                    ),
                  ),
                ),
                apiClientProvider.overrideWith((ref) {
                  final client = ApiClient(
                    storageService: ref.watch(secureStorageServiceProvider),
                    baseUrl: 'https://api.wasana.test/api/v1',
                  );
                  client.rawDio.httpClientAdapter = _AdminPackageStubAdapter((
                    options,
                  ) async {
                    capturedPost = options;
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'Paket berhasil dibuat',
                      'data': _packagePayload(
                        id: 10,
                        name: 'Paket Eksklusif',
                        price: 3000000,
                        crewCount: 7,
                      ),
                    }, 201);
                  });
                  return client;
                }),
              ],
              child: MaterialApp(
                theme: WasanaTheme.adminTheme,
                home: Navigator(
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => const AdminPackageFormScreen(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final textFields = find.byType(TextFormField);
          await tester.enterText(textFields.at(0), 'Paket Eksklusif');
          await tester.enterText(
            textFields.at(1),
            'Layanan penuh untuk pernikahan sakral dan mewah.',
          );
          await tester.enterText(textFields.at(2), '3000000');
          await tester.pumpAndSettle();
          expect(find.text('Tampilan harga: Rp3.000.000'), findsOneWidget);

          await tester.enterText(textFields.at(3), '7');

          // Fill first facility and add second facility then reorder second above first
          await tester.enterText(textFields.at(4), 'MC Profesional');
          await tester.ensureVisible(find.text('Tambah Fasilitas'));
          await tester.tap(find.text('Tambah Fasilitas'));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.byType(TextFormField).at(5),
            'Wedding Planner',
          );
          await tester.pumpAndSettle();

          await tester.ensureVisible(find.byTooltip('Naikkan Urutan 2'));
          await tester.tap(find.byTooltip('Naikkan Urutan 2'));
          await tester.pumpAndSettle();

          // Pick photo from mocked gallery and confirm preview is displayed
          await tester.ensureVisible(find.text('Pilih Foto dari Galeri'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Pilih Foto dari Galeri'));
          await tester.pumpAndSettle();

          expect(
            find.textContaining('Preview baru: aruna_cover.png'),
            findsOneWidget,
          );

          await tester.ensureVisible(find.text('Simpan Paket Baru'));
          await tester.tap(find.text('Simpan Paket Baru'));
          await tester.pumpAndSettle();

          expect(capturedPost, isNotNull);
          expect(capturedPost!.method, 'POST');
          expect(capturedPost!.path, '/admin/packages');
          expect(capturedPost!.data, isA<FormData>());

          final formData = capturedPost!.data as FormData;
          final fieldsMap = <String, List<String>>{};
          for (final entry in formData.fields) {
            fieldsMap.putIfAbsent(entry.key, () => <String>[]).add(entry.value);
          }
          expect(fieldsMap['name']?.single, 'Paket Eksklusif');
          expect(fieldsMap['price']?.single, '3000000');
          expect(fieldsMap['crew_count']?.single, '7');
          expect(fieldsMap['features[0]']?.single, 'Wedding Planner');
          expect(fieldsMap['features[1]']?.single, 'MC Profesional');
          expect(formData.files.map((e) => e.key), contains('image'));
        },
      );

      testWidgets(
        'keeps picked image and shows validation error when upload fails on edit (422)',
        (tester) async {
          RequestOptions? capturedUpdate;

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
                adminPackageImagePickerProvider.overrideWithValue(
                  AdminImagePickerService(
                    galleryPicker: () async => _FakePickedXFile(
                      bytes: _validPngBytes,
                      fileName: 'ganti_foto.png',
                      fileMimeType: 'image/png',
                    ),
                  ),
                ),
                apiClientProvider.overrideWith((ref) {
                  final client = ApiClient(
                    storageService: ref.watch(secureStorageServiceProvider),
                    baseUrl: 'https://api.wasana.test/api/v1',
                  );
                  client.rawDio.httpClientAdapter = _AdminPackageStubAdapter((
                    options,
                  ) async {
                    if (options.method == 'GET') {
                      return _jsonBody(<String, dynamic>{
                        'success': true,
                        'message': 'OK',
                        'data': _packagePayload(id: 2, name: 'Paket Maheswara'),
                      }, 200);
                    }
                    capturedUpdate = options;
                    return _jsonBody(<String, dynamic>{
                      'success': false,
                      'message': 'Validasi gambar gagal di server',
                      'errors': <String, dynamic>{
                        'image': <String>['Dimensi atau file gambar ditolak'],
                      },
                    }, 422);
                  });
                  return client;
                }),
              ],
              child: MaterialApp(
                theme: WasanaTheme.adminTheme,
                home: const AdminPackageFormScreen(packageId: '2'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.ensureVisible(find.text('Pilih Foto dari Galeri'));
          await tester.tap(find.text('Pilih Foto dari Galeri'));
          await tester.pumpAndSettle();

          await tester.ensureVisible(find.text('Simpan Perubahan Paket'));
          await tester.tap(find.text('Simpan Perubahan Paket'));
          await tester.pumpAndSettle();

          expect(capturedUpdate, isNotNull);
          expect(capturedUpdate!.method, 'POST');
          expect(capturedUpdate!.path, '/admin/packages/2');
          final form = capturedUpdate!.data as FormData;
          expect(
            form.fields.any((e) => e.key == '_method' && e.value == 'PATCH'),
            isTrue,
          );
          expect(
            find.text('Dimensi atau file gambar ditolak'),
            findsAtLeastNWidgets(1),
          );
          // Preview remains visible so user does not lose their selection
          expect(
            find.textContaining('Preview baru: ganti_foto.png'),
            findsOneWidget,
          );
        },
      );

      testWidgets('edit without image sends JSON PATCH with integer price', (
        tester,
      ) async {
        RequestOptions? capturedPatch;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionProvider.overrideWith(_StubAdminSessionNotifier.new),
              apiClientProvider.overrideWith((ref) {
                final client = ApiClient(
                  storageService: ref.watch(secureStorageServiceProvider),
                  baseUrl: 'https://api.wasana.test/api/v1',
                );
                client.rawDio.httpClientAdapter = _AdminPackageStubAdapter((
                  options,
                ) async {
                  if (options.method == 'PATCH') {
                    capturedPatch = options;
                    return _jsonBody(<String, dynamic>{
                      'success': true,
                      'message': 'OK',
                      'data': _packagePayload(id: 1, price: 1750000),
                    }, 200);
                  }
                  return _jsonBody(<String, dynamic>{
                    'success': true,
                    'message': 'OK',
                    'data': _packagePayload(id: 1, price: 1500000),
                  }, 200);
                });
                return client;
              }),
            ],
            child: MaterialApp(
              theme: WasanaTheme.adminTheme,
              home: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                    body: AdminPackageFormScreen(packageId: '1'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(2), '1750000');
        await tester.ensureVisible(find.text('Simpan Perubahan Paket'));
        await tester.tap(find.text('Simpan Perubahan Paket'));
        await tester.pumpAndSettle();

        expect(capturedPatch, isNotNull);
        expect(capturedPatch!.method, 'PATCH');
        expect(capturedPatch!.path, '/admin/packages/1');
        expect(capturedPatch!.data, isA<Map<String, dynamic>>());
        final body = capturedPatch!.data as Map<String, dynamic>;
        expect(body['price'], 1750000);
        expect(body['price'], isA<int>());
      });
    },
  );
}
