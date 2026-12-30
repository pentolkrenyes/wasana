import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/core/config/asset_config.dart';
import 'package:wasana_mobile/core/network/api_client.dart';
import 'package:wasana_mobile/core/storage/secure_storage_service.dart';
import 'package:wasana_mobile/core/theme/app_colors.dart';
import 'package:wasana_mobile/features/admin/dashboard/presentation/admin_dashboard_providers.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/features/customer/home/data/public_content_remote_data_source.dart';
import 'package:wasana_mobile/features/customer/home/data/public_content_repository.dart';
import 'package:wasana_mobile/features/customer/home/presentation/public_content_providers.dart';
import 'package:wasana_mobile/shared/models/admin_dashboard_model.dart';
import 'package:wasana_mobile/shared/models/app_settings_model.dart';
import 'package:wasana_mobile/shared/models/gallery_item_model.dart';
import 'package:wasana_mobile/shared/models/package_model.dart';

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

ResponseBody _jsonResponse(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

class _StubHomeNotifier extends HomeContentNotifier {
  @override
  Future<HomeContentData> build() async => const HomeContentData(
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

class _StubAdminDashboardNotifier extends AdminDashboardNotifier {
  @override
  Future<AdminDashboardModel> build() async => const AdminDashboardModel(
    statistics: AdminDashboardStatistics(
      totalClients: 2,
      totalBookings: 1,
      activeBookings: 1,
      pendingBookings: 1,
      contactedBookings: 0,
      negotiationBookings: 0,
      waitingConfirmationBookings: 0,
      confirmedBookings: 0,
      completedBookings: 0,
      cancelledBookings: 0,
      upcomingEvents: 0,
      activePackages: 3,
    ),
    statusSummary: <BookingStatusCount>[],
    recentBookings: <RecentBookingItem>[],
    upcomingEvents: <UpcomingEventItem>[],
  );
}

class _ThrowingAuthSessionNotifier extends AuthSessionNotifier {
  @override
  Future<void> restoreSession({bool force = false}) async {
    throw StateError('Simulated unexpected startup failure');
  }
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  testWidgets(
    'Animated splash screen shows #F9F4EA cream, official logo, 3 animated dots without Wedding Organizer tagline, then redirects guest to Welcome',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(
              const Duration(milliseconds: 500),
            ),
            homeContentProvider.overrideWith(_StubHomeNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );

      // Frame awal splash
      await tester.pump(const Duration(milliseconds: 60));

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, WasanaColors.brandCream);

      final logoImage = tester.widget<Image>(
        find.byKey(const Key('splash-official-logo')),
      );
      expect(
        (logoImage.image as AssetImage).assetName,
        AssetConfig.foregroundLogoAssetPath,
      );
      expect(find.textContaining('Wedding Organizer'), findsNothing);
      expect(find.textContaining('WEDDING ORGANIZER'), findsNothing);

      // Verifikasi 3 loading dots dengan warna brand #4B2E1E dan #C9A45C
      expect(find.byKey(const Key('splash-loading-dots')), findsOneWidget);
      final dot0 = tester.widget<Container>(
        find.byKey(const Key('splash-dot-0')),
      );
      final dot1 = tester.widget<Container>(
        find.byKey(const Key('splash-dot-1')),
      );
      final dot2 = tester.widget<Container>(
        find.byKey(const Key('splash-dot-2')),
      );
      expect(
        (dot0.decoration! as BoxDecoration).color,
        WasanaColors.brandDarkBrown,
      );
      expect((dot1.decoration! as BoxDecoration).color, WasanaColors.brandGold);
      expect(
        (dot2.decoration! as BoxDecoration).color,
        WasanaColors.brandDarkBrown,
      );

      // Verifikasi animasi fade & scale berjalan halus
      final opacityEarly = tester
          .widget<FadeTransition>(find.byType(FadeTransition).first)
          .opacity
          .value;
      await tester.pump(const Duration(milliseconds: 220));
      final opacityMid = tester
          .widget<FadeTransition>(find.byType(FadeTransition).first)
          .opacity
          .value;
      expect(opacityMid, greaterThanOrEqualTo(opacityEarly));

      // Selesaikan timer startup -> diarahkan ke Welcome dengan ikon resmi
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
      final welcomeLogo = tester.widget<Image>(
        find.byKey(const Key('wasana-official-logo')),
      );
      expect(
        (welcomeLogo.image as AssetImage).assetName,
        AssetConfig.roundedIconAssetPath,
      );
    },
  );

  testWidgets(
    'Startup restores authenticated Customer session cleanly after splash',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'wasana_access_token': '11|customer-valid-token',
      });

      final storage = SecureStorageService();
      final client = ApiClient(
        storageService: storage,
        baseUrl: 'https://api.wasana.web.id/api/v1',
        extraInterceptors: const <Interceptor>[],
      );
      client.rawDio.httpClientAdapter = _StubAdapter((options) async {
        if (options.path == '/profile') {
          return _jsonResponse(<String, dynamic>{
            'success': true,
            'message': 'Profil OK',
            'data': <String, dynamic>{
              'id': 7,
              'name': 'Dinda Melati',
              'phone': '6281234567890',
              'role': 'customer',
            },
          }, 200);
        }
        return _jsonResponse(<String, dynamic>{}, 404);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            secureStorageServiceProvider.overrideWithValue(storage),
            apiClientProvider.overrideWithValue(client),
            homeContentProvider.overrideWith(_StubHomeNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Halo, Dinda Melati'), findsOneWidget);
    },
  );

  testWidgets(
    'Startup restores authenticated Admin session cleanly after splash',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'wasana_access_token': '99|admin-valid-token',
      });

      final storage = SecureStorageService();
      final client = ApiClient(
        storageService: storage,
        baseUrl: 'https://api.wasana.web.id/api/v1',
        extraInterceptors: const <Interceptor>[],
      );
      client.rawDio.httpClientAdapter = _StubAdapter((options) async {
        if (options.path == '/profile') {
          return _jsonResponse(<String, dynamic>{
            'success': true,
            'message': 'Profil OK',
            'data': <String, dynamic>{
              'id': 1,
              'name': 'Admin WASANA',
              'phone': '6285869757356',
              'role': 'admin',
            },
          }, 200);
        }
        return _jsonResponse(<String, dynamic>{}, 404);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            secureStorageServiceProvider.overrideWithValue(storage),
            apiClientProvider.overrideWithValue(client),
            adminDashboardProvider.overrideWith(
              _StubAdminDashboardNotifier.new,
            ),
          ],
          child: const WasanaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Halo, Admin WASANA'), findsOneWidget);
    },
  );

  testWidgets(
    'Startup error falls back safely to Welcome without infinite splash loading',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashDurationProvider.overrideWithValue(Duration.zero),
            authSessionProvider.overrideWith(_ThrowingAuthSessionNotifier.new),
          ],
          child: const WasanaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang di WASANA'), findsOneWidget);
      expect(find.byKey(const Key('splash-loading-dots')), findsNothing);
    },
  );
}
