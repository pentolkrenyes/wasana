import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 25),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await tester.pump();
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  await tester.pumpAndSettle();
  expect(finder, findsAtLeastNWidgets(1));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Live Android back navigation traverses Welcome, Auth, Guest Tabs, and Package Detail against production API',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(secureStorageServiceProvider).clearSession();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WasanaApp(),
        ),
      );

      // 1. Welcome -> Masuk Akun -> Back ke Welcome
      await _pumpUntilFound(tester, find.text('Selamat Datang di WASANA'));
      await tester.tap(find.text('Masuk Akun'));
      await _pumpUntilFound(tester, find.text('Selamat Datang Kembali'));

      await tester.binding.handlePopRoute();
      await _pumpUntilFound(tester, find.text('Selamat Datang di WASANA'));

      // 2. Welcome -> Daftar Calon Pengantin -> Back ke Welcome
      await tester.tap(find.text('Daftar Calon Pengantin'));
      await _pumpUntilFound(tester, find.text('Daftar Akun'));

      await tester.binding.handlePopRoute();
      await _pumpUntilFound(tester, find.text('Selamat Datang di WASANA'));

      // 3. Welcome -> Jelajahi Layanan WASANA (live GET /settings, /packages, /gallery)
      await tester.tap(find.text('Jelajahi Layanan WASANA'));
      await _pumpUntilFound(tester, find.text('Beranda'));

      // Pulihkan secara wajar apabila satu request publik mengalami transient timeout di perangkat fisik.
      final homeReadyDeadline = DateTime.now().add(const Duration(seconds: 40));
      while (DateTime.now().isBefore(homeReadyDeadline)) {
        if (find
            .text('Selamat Datang, Calon Pengantin')
            .evaluate()
            .isNotEmpty) {
          break;
        }
        final retry = find.text('Coba Lagi');
        if (retry.evaluate().isNotEmpty) {
          await tester.tap(retry.first);
        }
        await Future<void>.delayed(const Duration(milliseconds: 400));
        await tester.pump();
      }
      await _pumpUntilFound(
        tester,
        find.text('Selamat Datang, Calon Pengantin'),
      );

      // 4. Beranda -> Tab Paket -> Detail Paket -> Back ke Paket -> Back ke Beranda
      await tester.tap(find.text('Paket'));
      await _pumpUntilFound(tester, find.text('Paket Layanan'));
      await _pumpUntilFound(tester, find.text('Lihat Detail'));

      await tester.ensureVisible(find.text('Lihat Detail').first);
      await tester.tap(find.text('Lihat Detail').first);
      await _pumpUntilFound(tester, find.text('Booking Paket Ini'));

      await tester.binding.handlePopRoute();
      await _pumpUntilFound(tester, find.text('Paket Layanan'));

      // Back dari Tab Paket ke Beranda
      await tester.binding.handlePopRoute();
      await _pumpUntilFound(
        tester,
        find.text('Selamat Datang, Calon Pengantin'),
      );

      // 5. Guest tap Tab Booking Saya -> redirect Login -> Back ke Beranda -> Back ke Welcome
      await tester.tap(find.text('Booking Saya'));
      await _pumpUntilFound(tester, find.text('Selamat Datang Kembali'));

      await tester.binding.handlePopRoute();
      await _pumpUntilFound(
        tester,
        find.text('Selamat Datang, Calon Pengantin'),
      );

      await tester.binding.handlePopRoute();
      await _pumpUntilFound(tester, find.text('Selamat Datang di WASANA'));
    },
  );
}
