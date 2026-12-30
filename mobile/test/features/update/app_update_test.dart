import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/core/config/app_config.dart';
import 'package:wasana_mobile/core/storage/secure_storage_service.dart';
import 'package:wasana_mobile/core/theme/app_theme.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/features/update/data/app_update_remote_data_source.dart';
import 'package:wasana_mobile/features/update/data/app_update_repository.dart';
import 'package:wasana_mobile/features/update/domain/app_update_info.dart';
import 'package:wasana_mobile/features/update/presentation/app_update_providers.dart';
import 'package:wasana_mobile/features/update/presentation/widgets/app_update_listener.dart';
import 'package:wasana_mobile/features/update/presentation/widgets/update_available_banner.dart';
import 'package:wasana_mobile/features/update/presentation/widgets/update_settings_section.dart';

class _StubDioAdapter implements HttpClientAdapter {
  _StubDioAdapter(this.handler);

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

Map<String, dynamic> _validManifestJson({
  int versionCode = 2,
  String versionName = '1.0.1',
  int minimumSupportedVersionCode = 1,
  bool mandatoryUpdate = false,
  String apkUrl = 'https://wasana.web.id/download/releases/wasana-1.0.1-2.apk',
  String releasePageUrl = 'https://wasana.web.id/download/',
  String sha256 =
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  int sizeBytes = 24680123,
  List<String> releaseNotes = const <String>[
    'Menambahkan pemeriksaan pembaruan aplikasi WASANA.',
    'Peningkatan stabilitas dan kompatibilitas Android.',
  ],
}) {
  return <String, dynamic>{
    'schema_version': 1,
    'app_name': 'WASANA',
    'platform': 'android',
    'package_name': 'com.wasana.wasana_mobile',
    'version_name': versionName,
    'version_code': versionCode,
    'minimum_supported_version_code': minimumSupportedVersionCode,
    'mandatory_update': mandatoryUpdate,
    'apk_url': apkUrl,
    'release_page_url': releasePageUrl,
    'sha256': sha256,
    'size_bytes': sizeBytes,
    'released_at': '2026-12-30T11:30:00+07:00',
    'release_notes': releaseNotes,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('AppConfig update URL validation', () {
    test('returns official HTTPS default manifest URL', () {
      expect(
        AppConfig.resolveUpdateManifestUrl(
          env: AppEnvironment.production,
          definedManifestUrl: '',
          isRelease: true,
        ),
        'https://wasana.web.id/download/version.json',
      );
    });

    test('rejects HTTP or untrusted host in production/release mode', () {
      expect(
        () => AppConfig.resolveUpdateManifestUrl(
          env: AppEnvironment.production,
          definedManifestUrl: 'http://wasana.web.id/download/version.json',
          isRelease: true,
        ),
        throwsStateError,
      );
      expect(
        () => AppConfig.resolveUpdateManifestUrl(
          env: AppEnvironment.production,
          definedManifestUrl: 'https://evil.example.com/version.json',
          isRelease: true,
        ),
        throwsStateError,
      );
    });
  });

  group('AppUpdateManifestValidator', () {
    test('parses valid manifest and normalizes sha256 to lowercase', () {
      final parsed = AppUpdateManifestValidator.parseAndValidate(
        _validManifestJson(
          sha256: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
        ),
      );
      expect(parsed.versionCode, 2);
      expect(parsed.versionName, '1.0.1');
      expect(parsed.packageName, 'com.wasana.wasana_mobile');
      expect(
        parsed.sha256,
        'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
      );
      expect(parsed.releaseNotes, hasLength(2));
    });

    test(
      'rejects untrusted domains, HTTP URLs, bad SHA-256, and bad fields',
      () {
        expect(
          () => AppUpdateManifestValidator.parseAndValidate('not-json'),
          throwsA(isA<AppUpdateManifestException>()),
        );
        expect(
          () => AppUpdateManifestValidator.parseAndValidate(
            _validManifestJson(
              apkUrl:
                  'http://wasana.web.id/download/releases/wasana-1.0.1-2.apk',
            ),
          ),
          throwsA(isA<AppUpdateManifestException>()),
        );
        expect(
          () => AppUpdateManifestValidator.parseAndValidate(
            _validManifestJson(
              apkUrl: 'https://evil.example.org/wasana-1.0.1-2.apk',
            ),
          ),
          throwsA(isA<AppUpdateManifestException>()),
        );
        expect(
          () => AppUpdateManifestValidator.parseAndValidate(
            _validManifestJson(
              apkUrl: 'https://wasana.web.id/download/not-an-apk.zip',
            ),
          ),
          throwsA(isA<AppUpdateManifestException>()),
        );
        expect(
          () => AppUpdateManifestValidator.parseAndValidate(
            _validManifestJson(sha256: '12345'),
          ),
          throwsA(isA<AppUpdateManifestException>()),
        );
        expect(
          () => AppUpdateManifestValidator.parseAndValidate(
            _validManifestJson(sizeBytes: 0),
          ),
          throwsA(isA<AppUpdateManifestException>()),
        );
        expect(
          () => AppUpdateManifestValidator.parseAndValidate(
            _validManifestJson(releaseNotes: const <String>[]),
          ),
          throwsA(isA<AppUpdateManifestException>()),
        );

        final wrongPackage = _validManifestJson();
        wrongPackage['package_name'] = 'com.fake.wasana';
        expect(
          () => AppUpdateManifestValidator.parseAndValidate(wrongPackage),
          throwsA(isA<AppUpdateManifestException>()),
        );
      },
    );
  });

  group('AppUpdateRepository', () {
    test(
      'detects newer version, omits auth header, and saves last checked time',
      () async {
        RequestOptions? capturedRequest;
        final dio = Dio();
        dio.httpClientAdapter = _StubDioAdapter((options) async {
          capturedRequest = options;
          return ResponseBody.fromString(
            jsonEncode(
              _validManifestJson(versionCode: 2, versionName: '1.0.1'),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });

        final launchedUris = <Uri>[];
        final storage = SecureStorageService();
        final repo = AppUpdateRepository(
          remoteDataSource: AppUpdateRemoteDataSource(dio: dio),
          storageService: storage,
          installedAppReader: () async => const InstalledAppInfo(
            packageName: 'com.wasana.wasana_mobile',
            versionName: '1.0.0',
            versionCode: 1,
          ),
          externalUrlLauncher: (uri) async {
            launchedUris.add(uri);
            return true;
          },
          nowProvider: () => DateTime.utc(2026, 12, 30, 5, 0),
        );

        final result = await repo.checkForUpdates();

        expect(capturedRequest?.headers.containsKey('Authorization'), isFalse);
        expect(result.hasError, isFalse);
        expect(result.hasUpdate, isTrue);
        expect(result.isMandatory, isFalse);
        expect(result.availableUpdate?.versionCode, 2);
        expect(await repo.getLastCheckedAt(), DateTime.utc(2026, 12, 30, 5, 0));

        final launched = await repo.openApkDownload(result.availableUpdate!);
        expect(launched, isTrue);
        expect(
          launchedUris,
          contains(
            Uri.parse(
              'https://wasana.web.id/download/releases/wasana-1.0.1-2.apk',
            ),
          ),
        );
      },
    );

    test(
      'reports up-to-date when installed versionCode >= remote versionCode',
      () async {
        final dio = Dio()
          ..httpClientAdapter = _StubDioAdapter((options) async {
            return ResponseBody.fromString(
              jsonEncode(
                _validManifestJson(versionCode: 2, versionName: '1.0.1'),
              ),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          });

        final repo = AppUpdateRepository(
          remoteDataSource: AppUpdateRemoteDataSource(dio: dio),
          storageService: SecureStorageService(),
          installedAppReader: () async => const InstalledAppInfo(
            packageName: 'com.wasana.wasana_mobile',
            versionName: '1.0.1',
            versionCode: 2,
          ),
        );

        final result = await repo.checkForUpdates();
        expect(result.hasError, isFalse);
        expect(result.hasUpdate, isFalse);
        expect(result.isUpToDate, isTrue);
      },
    );

    test(
      'marks update mandatory when below minimum_supported_version_code',
      () async {
        final dio = Dio()
          ..httpClientAdapter = _StubDioAdapter((options) async {
            return ResponseBody.fromString(
              jsonEncode(
                _validManifestJson(
                  versionCode: 3,
                  versionName: '1.1.0',
                  minimumSupportedVersionCode: 2,
                  mandatoryUpdate: false,
                ),
              ),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          });

        final repo = AppUpdateRepository(
          remoteDataSource: AppUpdateRemoteDataSource(dio: dio),
          storageService: SecureStorageService(),
          installedAppReader: () async => const InstalledAppInfo(
            packageName: 'com.wasana.wasana_mobile',
            versionName: '1.0.0',
            versionCode: 1,
          ),
        );

        final result = await repo.checkForUpdates();
        expect(result.hasUpdate, isTrue);
        expect(result.isMandatory, isTrue);
      },
    );

    test('handles timeout/offline gracefully without throwing', () async {
      final dio = Dio()
        ..httpClientAdapter = _StubDioAdapter((options) async {
          throw DioException.connectionTimeout(
            timeout: const Duration(seconds: 8),
            requestOptions: options,
          );
        });

      final repo = AppUpdateRepository(
        remoteDataSource: AppUpdateRemoteDataSource(dio: dio),
        storageService: SecureStorageService(),
        installedAppReader: () async => const InstalledAppInfo(
          packageName: 'com.wasana.wasana_mobile',
          versionName: '1.0.1',
          versionCode: 2,
        ),
      );

      final result = await repo.checkForUpdates();
      expect(result.hasError, isTrue);
      expect(result.hasUpdate, isFalse);
      expect(result.errorMessage, contains('koneksi internet'));
    });
  });

  group('Update UI & Notification Flow', () {
    Widget buildHarness({
      required AppUpdateRepository repository,
      required Widget child,
      bool autoCheckEnabled = true,
      ThemeData? theme,
    }) {
      return ProviderScope(
        overrides: [
          secureStorageServiceProvider.overrideWithValue(
            SecureStorageService(),
          ),
          appUpdateRepositoryProvider.overrideWithValue(repository),
          appUpdateAutoCheckEnabledProvider.overrideWithValue(autoCheckEnabled),
        ],
        child: MaterialApp(
          theme: theme ?? WasanaTheme.customerTheme,
          home: Scaffold(body: AppUpdateListener(child: child)),
        ),
      );
    }

    testWidgets(
      'auto check shows dialog once per session, dismisses cleanly, and opens APK link',
      (tester) async {
        final launchedUris = <Uri>[];
        final dio = Dio()
          ..httpClientAdapter = _StubDioAdapter((options) async {
            return ResponseBody.fromString(
              jsonEncode(
                _validManifestJson(versionCode: 2, versionName: '1.0.1'),
              ),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          });

        final repo = AppUpdateRepository(
          remoteDataSource: AppUpdateRemoteDataSource(dio: dio),
          storageService: SecureStorageService(),
          installedAppReader: () async => const InstalledAppInfo(
            packageName: 'com.wasana.wasana_mobile',
            versionName: '1.0.0',
            versionCode: 1,
          ),
          externalUrlLauncher: (uri) async {
            launchedUris.add(uri);
            return true;
          },
        );

        await tester.pumpWidget(
          buildHarness(
            repository: repo,
            child: ListView(
              children: const <Widget>[
                UpdateAvailableBannerSlot(),
                UpdateSettingsSection(),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pembaruan Aplikasi Tersedia'), findsOneWidget);
        expect(find.text('Versi 1.0.1 (Build 2)'), findsOneWidget);

        await tester.tap(find.text('Unduh Pembaruan'));
        await tester.pumpAndSettle();
        expect(
          launchedUris,
          contains(
            Uri.parse(
              'https://wasana.web.id/download/releases/wasana-1.0.1-2.apk',
            ),
          ),
        );

        // Banner tetap ada setelah dialog unduh ditutup tanpa klik "Nanti".
        expect(find.text('Versi Baru WASANA v1.0.1 Tersedia'), findsOneWidget);

        await tester.tap(find.text('Nanti').first);
        await tester.pumpAndSettle();
        expect(find.text('Versi Baru WASANA v1.0.1 Tersedia'), findsNothing);
      },
    );

    testWidgets('manual update check button handles up-to-date state safely', (
      tester,
    ) async {
      final dio = Dio()
        ..httpClientAdapter = _StubDioAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode(
              _validManifestJson(versionCode: 2, versionName: '1.0.1'),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });

      final repo = AppUpdateRepository(
        remoteDataSource: AppUpdateRemoteDataSource(dio: dio),
        storageService: SecureStorageService(),
        installedAppReader: () async => const InstalledAppInfo(
          packageName: 'com.wasana.wasana_mobile',
          versionName: '1.0.1',
          versionCode: 2,
        ),
      );

      await tester.pumpWidget(
        buildHarness(
          repository: repo,
          autoCheckEnabled: false,
          theme: WasanaTheme.adminTheme,
          child: const SingleChildScrollView(child: UpdateSettingsSection()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Versi 1.0.1 (Build 2)'), findsOneWidget);
      expect(find.text('Periksa Pembaruan'), findsOneWidget);

      await tester.tap(find.text('Periksa Pembaruan'));
      await tester.pumpAndSettle();

      expect(
        find.text('Aplikasi WASANA sudah menggunakan versi terbaru.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'manual update check shows safe offline message without crashing',
      (tester) async {
        final dio = Dio()
          ..httpClientAdapter = _StubDioAdapter((options) async {
            throw DioException.connectionError(
              reason: 'Offline',
              requestOptions: options,
            );
          });

        final repo = AppUpdateRepository(
          remoteDataSource: AppUpdateRemoteDataSource(dio: dio),
          storageService: SecureStorageService(),
          installedAppReader: () async => const InstalledAppInfo(
            packageName: 'com.wasana.wasana_mobile',
            versionName: '1.0.1',
            versionCode: 2,
          ),
        );

        await tester.pumpWidget(
          buildHarness(
            repository: repo,
            autoCheckEnabled: false,
            child: const SingleChildScrollView(child: UpdateSettingsSection()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Periksa Pembaruan'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Periksa koneksi internet Anda.'),
          findsWidgets,
        );
      },
    );
  });
}
