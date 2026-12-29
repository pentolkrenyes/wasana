import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/app/app_providers.dart';
import 'package:wasana_mobile/app/app_router.dart';
import 'package:wasana_mobile/core/network/api_exceptions.dart';
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/features/admin/packages/data/package_image_picker_service.dart';
import 'package:wasana_mobile/features/admin/packages/presentation/admin_package_providers.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/features/customer/bookings/presentation/booking_providers.dart';
import 'package:wasana_mobile/shared/models/booking_status.dart';

const String _e2eAdminPhone = String.fromEnvironment('E2E_ADMIN_PHONE');
const String _e2eAdminPassword = String.fromEnvironment('E2E_ADMIN_PASSWORD');

// Valid 1x1 PNG bytes for multipart upload integration test.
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

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 25),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      return;
    }
  }
  fail('Timed out waiting for widget: $finder');
}

Future<void> _pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 25),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isEmpty) {
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      return;
    }
  }
  fail('Timed out waiting for widget to disappear: $finder');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'WASANA Live E2E Scenarios A, B, C, D, E + Upload + Auth Persistence',
    (tester) async {
      expect(
        _e2eAdminPhone,
        isNotEmpty,
        reason: 'Pass --dart-define=E2E_ADMIN_PHONE=...',
      );
      expect(
        _e2eAdminPassword,
        isNotEmpty,
        reason: 'Pass --dart-define=E2E_ADMIN_PASSWORD=...',
      );

      final suffix = (DateTime.now().millisecondsSinceEpoch % 900000) + 100000;
      final customerAPhone =
          '0812$suffix'
          '1';
      final customerAEmail = 'e2e_a_$suffix@wasana.test';
      final customerAPassword = 'CustomerPass$suffix';
      final customerBPhone =
          '0813$suffix'
          '2';
      final customerBEmail = 'e2e_b_$suffix@wasana.test';
      final customerBPassword = 'CustomerPass$suffix';

      final container = ProviderContainer(
        overrides: [
          splashDurationProvider.overrideWithValue(Duration.zero),
          adminPackageImagePickerProvider.overrideWithValue(
            AdminImagePickerService(
              galleryPicker: () async => _FakePickedXFile(
                bytes: _validPngBytes,
                fileName: 'e2e_aruna_cover.png',
                fileMimeType: 'image/png',
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Pastikan sesi awal perangkat bersih sebelum mulai.
      await container.read(secureStorageServiceProvider).clearSession();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WasanaApp(),
        ),
      );

      // ================================================================
      // SKENARIO A — Customer Baru (Registrasi, Paket, Detail, Booking)
      // ================================================================
      await _pumpUntilFound(tester, find.text('Daftar Calon Pengantin'));
      await tester.tap(find.text('Daftar Calon Pengantin'));
      await _pumpUntilFound(tester, find.text('Daftar Sekarang'));

      final regFieldsA = find.byType(TextFormField);
      await tester.enterText(regFieldsA.at(0), 'Aulia E2E $suffix');
      await tester.enterText(regFieldsA.at(1), customerAPhone);
      await tester.enterText(regFieldsA.at(2), customerAEmail);
      await tester.enterText(regFieldsA.at(3), customerAPassword);
      await tester.enterText(regFieldsA.at(4), customerAPassword);

      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));

      await _pumpUntilFound(tester, find.text('Halo, Aulia E2E $suffix'));
      expect(container.read(authSessionProvider).isCustomer, isTrue);

      // Buka tab Paket & pastikan data paket nyata dari backend tampil
      await tester.tap(find.text('Paket'));
      await _pumpUntilFound(tester, find.text('Paket Aruna'));
      expect(find.textContaining('Rp1.500.000'), findsAtLeastNWidgets(1));

      await tester.ensureVisible(find.text('Paket Aruna').first);
      await tester.tap(find.text('Paket Aruna').first);
      await _pumpUntilFound(tester, find.text('Booking Paket Ini'));
      expect(find.text('4 Crew'), findsOneWidget);

      // Mulai booking Paket Aruna
      await tester.ensureVisible(find.text('Booking Paket Ini'));
      await tester.tap(find.text('Booking Paket Ini'));
      await _pumpUntilFound(tester, find.text('Tinjau Ringkasan Booking'));

      final bookingFieldsA = find.byType(TextFormField);
      await tester.enterText(bookingFieldsA.at(0), 'Aulia Putri E2E');
      await tester.enterText(bookingFieldsA.at(1), 'Bima Pratama E2E');

      await tester.ensureVisible(find.text('Pilih Tanggal'));
      await tester.tap(find.text('Pilih Tanggal'));
      await _pumpUntilFound(tester, find.text('Pilih'));
      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pilih Jam'));
      await tester.tap(find.text('Pilih Jam'));
      await _pumpUntilFound(tester, find.text('Pilih'));
      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      await tester.enterText(bookingFieldsA.at(3), 'Pendopo Agung E2E');
      await tester.enterText(
        bookingFieldsA.at(4),
        'Jl. Malioboro No. 10 Yogyakarta',
      );

      await tester.ensureVisible(find.text('Tinjau Ringkasan Booking'));
      await tester.tap(find.text('Tinjau Ringkasan Booking'));
      await _pumpUntilFound(tester, find.text('Konfirmasi Booking'));

      await tester.ensureVisible(find.text('Konfirmasi Booking'));
      await tester.tap(find.text('Konfirmasi Booking'));
      await _pumpUntilFound(tester, find.text('Ya, Kirim'));
      await tester.tap(find.text('Ya, Kirim'));

      await _pumpUntilFound(tester, find.text('Booking Berhasil Dikirim'));
      expect(find.text('Menunggu Diproses'), findsOneWidget);

      await tester.tap(find.text('Lihat Booking Saya'));
      await _pumpUntilFound(tester, find.textContaining('WSN-'));

      // Ambil ID & kode booking aktual Customer A dari API live
      final customerABookings = await container
          .read(bookingRemoteDataSourceProvider)
          .getMyBookings();
      expect(customerABookings.items, isNotEmpty);
      final bookingA = customerABookings.items.first;
      expect(bookingA.packagePriceSnapshot, 1500000);
      final bookingACode = bookingA.bookingCode;
      final bookingAId = bookingA.id;

      // Logout Customer A lewat Profil
      await tester.tap(find.text('Profil'));
      await _pumpUntilFound(tester, find.text('Keluar Akun'));
      await tester.ensureVisible(find.text('Keluar Akun'));
      await tester.tap(find.text('Keluar Akun'));
      await _pumpUntilFound(tester, find.text('Ya, Keluar'));
      await tester.tap(find.text('Ya, Keluar'));
      await _pumpUntilFound(tester, find.text('Selamat Datang di WASANA'));

      // ================================================================
      // SKENARIO C (Persiapan Booking Kedua di Tanggal Sama) + SKENARIO E
      // ================================================================
      await tester.tap(find.text('Daftar Calon Pengantin'));
      await _pumpUntilFound(tester, find.text('Daftar Sekarang'));

      final regFieldsB = find.byType(TextFormField);
      await tester.enterText(regFieldsB.at(0), 'Citra E2E $suffix');
      await tester.enterText(regFieldsB.at(1), customerBPhone);
      await tester.enterText(regFieldsB.at(2), customerBEmail);
      await tester.enterText(regFieldsB.at(3), customerBPassword);
      await tester.enterText(regFieldsB.at(4), customerBPassword);

      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));
      await _pumpUntilFound(tester, find.text('Halo, Citra E2E $suffix'));

      // Buat booking kedua pada TANGGAL ACARA YANG SAMA (default today + 7)
      await tester.tap(find.text('Paket'));
      await _pumpUntilFound(tester, find.text('Paket Maheswara'));
      await tester.ensureVisible(find.text('Paket Maheswara'));
      await tester.tap(find.text('Paket Maheswara'));
      await _pumpUntilFound(tester, find.text('Booking Paket Ini'));
      await tester.ensureVisible(find.text('Booking Paket Ini'));
      await tester.tap(find.text('Booking Paket Ini'));
      await _pumpUntilFound(tester, find.text('Tinjau Ringkasan Booking'));

      final bookingFieldsB = find.byType(TextFormField);
      await tester.enterText(bookingFieldsB.at(0), 'Citra Dewi E2E');
      await tester.enterText(bookingFieldsB.at(1), 'Raka Wijaya E2E');

      await tester.ensureVisible(find.text('Pilih Tanggal'));
      await tester.tap(find.text('Pilih Tanggal'));
      await _pumpUntilFound(tester, find.text('Pilih'));
      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pilih Jam'));
      await tester.tap(find.text('Pilih Jam'));
      await _pumpUntilFound(tester, find.text('Pilih'));
      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      await tester.enterText(bookingFieldsB.at(3), 'Balai Agung E2E');
      await tester.enterText(
        bookingFieldsB.at(4),
        'Jl. Sudirman No. 25 Yogyakarta',
      );

      await tester.ensureVisible(find.text('Tinjau Ringkasan Booking'));
      await tester.tap(find.text('Tinjau Ringkasan Booking'));
      await _pumpUntilFound(tester, find.text('Konfirmasi Booking'));
      await tester.ensureVisible(find.text('Konfirmasi Booking'));
      await tester.tap(find.text('Konfirmasi Booking'));
      await _pumpUntilFound(tester, find.text('Ya, Kirim'));
      await tester.tap(find.text('Ya, Kirim'));
      await _pumpUntilFound(tester, find.text('Booking Berhasil Dikirim'));

      final customerBBookings = await container
          .read(bookingRemoteDataSourceProvider)
          .getMyBookings();
      final bookingBCode = customerBBookings.items.first.bookingCode;

      // SKENARIO E — Verifikasi batas akses backend nyata dengan token Customer B
      final liveClient = container.read(apiClientProvider);

      ApiException? crossReadError;
      try {
        await liveClient.get<dynamic>(
          '/my-bookings/$bookingAId',
          decoder: (d) => d,
        );
      } on ApiException catch (e) {
        crossReadError = e;
      }
      expect(crossReadError?.statusCode, 404);

      ApiException? adminDashError;
      try {
        await liveClient.get<dynamic>('/admin/dashboard', decoder: (d) => d);
      } on ApiException catch (e) {
        adminDashError = e;
      }
      expect(adminDashError?.statusCode, 403);

      ApiException? adminPkgError;
      try {
        await liveClient.post<dynamic>(
          '/admin/packages',
          data: <String, dynamic>{'name': 'Forbidden'},
          decoder: (d) => d,
        );
      } on ApiException catch (e) {
        adminPkgError = e;
      }
      expect(adminPkgError?.statusCode, 403);

      ApiException? adminStatusError;
      try {
        await liveClient.patch<dynamic>(
          '/admin/bookings/$bookingAId/status',
          data: <String, dynamic>{'status': 'confirmed'},
          decoder: (d) => d,
        );
      } on ApiException catch (e) {
        adminStatusError = e;
      }
      expect(adminStatusError?.statusCode, 403);

      // GoRouter guard tetap menolak Customer B mengakses /admin/dashboard
      container.read(routerProvider).go(AppRoutes.adminDashboard);
      await tester.pumpAndSettle();
      expect(container.read(routerProvider).state.uri.path, AppRoutes.home);

      // Logout Customer B
      await tester.tap(find.text('Profil'));
      await _pumpUntilFound(tester, find.text('Keluar Akun'));
      await tester.ensureVisible(find.text('Keluar Akun'));
      await tester.tap(find.text('Keluar Akun'));
      await _pumpUntilFound(tester, find.text('Ya, Keluar'));
      await tester.tap(find.text('Ya, Keluar'));
      await _pumpUntilFound(tester, find.text('Selamat Datang di WASANA'));

      // ================================================================
      // SKENARIO B, C, D — Admin Login, Dashboard, Status + 409, & Edit Paket
      // ================================================================
      await tester.tap(find.text('Masuk Akun'));
      await _pumpUntilFound(tester, find.text('Selamat Datang Kembali'));

      final loginFieldsAdmin = find.byType(TextFormField);
      await tester.enterText(loginFieldsAdmin.at(0), _e2eAdminPhone);
      await tester.enterText(loginFieldsAdmin.at(1), _e2eAdminPassword);
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));

      await _pumpUntilFound(tester, find.text('Ringkasan Utama'));
      expect(container.read(authSessionProvider).isAdmin, isTrue);

      // Buka tab Booking & cari booking Customer A
      await tester.tap(find.text('Booking'));
      await _pumpUntilFound(tester, find.text(bookingACode));
      await tester.tap(find.text(bookingACode));
      await _pumpUntilFound(
        tester,
        find.text('Ubah Status & Catatan Internal'),
      );

      // Skenario B: Ubah pending -> contacted + internal_note
      await tester.tap(find.text('Ubah Status & Catatan Internal'));
      await _pumpUntilFound(tester, find.text('Ubah Status Booking'));

      final statusFields = find.byType(TextFormField);
      await tester.enterText(
        statusFields.at(0),
        'Sudah dihubungi admin E2E via WhatsApp',
      );
      await tester.enterText(
        statusFields.at(1),
        'RAHASIA_INTERNAL_E2E_$suffix',
      );
      await tester.tap(find.text('Konfirmasi'));
      await _pumpUntilGone(tester, find.text('Ubah Status Booking'));
      await _pumpUntilFound(tester, find.text('Sudah Dihubungi'));

      // Skenario C Langkah 1: Konfirmasi Booking A -> confirmed (mengunci tanggal)
      await tester.tap(find.text('Ubah Status & Catatan Internal'));
      await _pumpUntilFound(tester, find.text('Ubah Status Booking'));
      await tester.tap(
        find.byType(DropdownButtonFormField<BookingStatus>).first,
      );
      await _pumpUntilFound(tester, find.text('Dikonfirmasi'));
      await tester.tap(find.text('Dikonfirmasi').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konfirmasi'));
      await _pumpUntilGone(tester, find.text('Ubah Status Booking'));
      await _pumpUntilFound(tester, find.text('Dikonfirmasi'));

      // Kembali ke daftar booking & uji Booking B pada TANGGAL YANG SAMA -> 409 Conflict!
      await tester.pageBack();
      await _pumpUntilFound(tester, find.text(bookingBCode));
      await tester.ensureVisible(find.text(bookingBCode));
      await tester.tap(find.text(bookingBCode));
      await _pumpUntilFound(
        tester,
        find.text('Ubah Status & Catatan Internal'),
      );

      await tester.tap(find.text('Ubah Status & Catatan Internal'));
      await _pumpUntilFound(tester, find.text('Ubah Status Booking'));
      await tester.tap(
        find.byType(DropdownButtonFormField<BookingStatus>).first,
      );
      await _pumpUntilFound(tester, find.text('Dikonfirmasi'));
      await tester.tap(find.text('Dikonfirmasi').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konfirmasi'));

      await _pumpUntilFound(
        tester,
        find.text(
          'Tanggal acara sudah digunakan oleh booking lain. Silakan periksa kalender pemesanan.',
        ),
      );
      await tester.tap(find.text('Batal'));
      await _pumpUntilGone(tester, find.text('Ubah Status Booking'));
      await _pumpUntilFound(tester, find.text('Menunggu Diproses'));
      await tester.pageBack();

      // Skenario D + Upload Foto: Buka detail Paket Aruna lalu Edit harga -> 1750000 + upload PNG
      await _pumpUntilFound(tester, find.text('Paket'));
      await tester.tap(find.text('Paket'));
      await _pumpUntilFound(tester, find.text('Paket Aruna'));
      await tester.ensureVisible(find.text('Paket Aruna').first);
      await tester.tap(find.text('Paket Aruna').first);
      await _pumpUntilFound(tester, find.text('Edit Paket'));
      await tester.ensureVisible(find.text('Edit Paket'));
      await tester.tap(find.text('Edit Paket'));
      await _pumpUntilFound(tester, find.text('Simpan Perubahan Paket'));

      final pkgFields = find.byType(TextFormField);
      await tester.enterText(pkgFields.at(2), '1750000');

      await tester.ensureVisible(find.text('Pilih Foto dari Galeri'));
      await tester.tap(find.text('Pilih Foto dari Galeri'));
      await _pumpUntilFound(tester, find.textContaining('e2e_aruna_cover.png'));

      await tester.ensureVisible(find.text('Simpan Perubahan Paket'));
      await tester.tap(find.text('Simpan Perubahan Paket'));
      await _pumpUntilGone(tester, find.text('Simpan Perubahan Paket'));
      await _pumpUntilFound(tester, find.text('Edit Paket'));
      expect(find.textContaining('Rp1.750.000'), findsAtLeastNWidgets(1));
      await tester.pageBack();
      await _pumpUntilFound(tester, find.text('Kelola Paket'));

      // Cek Klien read-only (hanya customer, ada booking count)
      await tester.tap(find.text('Klien'));
      await _pumpUntilFound(tester, find.text('Data Klien'));
      await _pumpUntilFound(tester, find.text('Aulia E2E $suffix'));
      expect(find.text('Admin E2E WASANA'), findsNothing);

      // Logout Admin
      await tester.tap(find.text('Profil'));
      await _pumpUntilFound(tester, find.text('Keluar Akun Admin'));
      await tester.ensureVisible(find.text('Keluar Akun Admin'));
      await tester.tap(find.text('Keluar Akun Admin'));
      await _pumpUntilFound(tester, find.text('Ya, Keluar'));
      await tester.tap(find.text('Ya, Keluar'));
      await _pumpUntilFound(tester, find.text('Selamat Datang di WASANA'));

      // ================================================================
      // VERIFIKASI FINAL CUSTOMER A:
      // 1. Status terkonfirmasi dari Admin (Skenario B)
      // 2. Snapshot harga tetap Rp1.500.000 walau katalog jadi Rp1.750.000 (Skenario D)
      // 3. internal_note Admin TIDAK PERNAH muncul (Skenario B/E)
      // 4. Token invalid memicu 401 -> keluar otomatis (QA Session)
      // ================================================================
      await tester.tap(find.text('Masuk Akun'));
      await _pumpUntilFound(tester, find.text('Selamat Datang Kembali'));

      final loginFieldsCustA = find.byType(TextFormField);
      await tester.enterText(loginFieldsCustA.at(0), customerAPhone);
      await tester.enterText(loginFieldsCustA.at(1), customerAPassword);
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await _pumpUntilFound(tester, find.text('Halo, Aulia E2E $suffix'));

      // Katalog paket menampilkan harga baru Rp1.750.000
      await tester.tap(find.text('Paket'));
      await _pumpUntilFound(tester, find.textContaining('Rp1.750.000'));

      // Booking Saya menampilkan status terbaru Dikonfirmasi & harga snapshot lama Rp1.500.000
      await tester.tap(find.text('Booking Saya'));
      await _pumpUntilFound(tester, find.text(bookingACode));
      await tester.tap(find.text(bookingACode));
      await _pumpUntilFound(tester, find.text('Timeline Status Pemesanan'));

      expect(find.text('Dikonfirmasi'), findsAtLeastNWidgets(1));
      expect(find.text('Rp1.500.000'), findsOneWidget);
      expect(find.text('Rp1.750.000'), findsNothing);
      expect(find.textContaining('RAHASIA_INTERNAL_E2E_'), findsNothing);

      // Uji token invalid -> 401 otomatis membersihkan sesi ke login
      await container
          .read(secureStorageServiceProvider)
          .writeToken('99999|invalidExpiredToken');
      try {
        await liveClient.get<dynamic>('/profile', decoder: (d) => d);
      } on ApiException catch (_) {}
      await _pumpUntilFound(tester, find.text('Selamat Datang Kembali'));
      expect(
        container.read(authSessionProvider).status,
        AuthStatus.unauthenticated,
      );
    },
  );
}
