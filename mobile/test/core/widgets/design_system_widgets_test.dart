import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wasana_mobile/core/theme/app_theme.dart';
import 'package:wasana_mobile/core/widgets/wasana_widgets.dart';
import 'package:wasana_mobile/shared/models/booking_status.dart';
import 'package:wasana_mobile/shared/models/package_feature_model.dart';
import 'package:wasana_mobile/shared/models/package_model.dart';

Widget _wrapWithTheme(ThemeData theme, Widget child) {
  final isDark = theme.brightness == Brightness.dark;
  return MaterialApp(
    key: ValueKey<Brightness>(theme.brightness),
    theme: theme,
    darkTheme: theme,
    themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: SafeArea(child: child)),
  );
}

void main() {
  group('Themes', () {
    testWidgets('CustomerTheme and AdminTheme expose expected colors', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          WasanaTheme.customerTheme,
          Builder(
            builder: (context) {
              final theme = Theme.of(context);
              expect(
                theme.scaffoldBackgroundColor,
                WasanaColors.ivoryBackground,
              );
              expect(theme.colorScheme.brightness, Brightness.light);
              expect(theme.colorScheme.tertiary, WasanaColors.champagneGold);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(
        _wrapWithTheme(
          WasanaTheme.adminTheme,
          Builder(
            builder: (context) {
              final theme = Theme.of(context);
              expect(
                theme.scaffoldBackgroundColor,
                WasanaColors.adminBackground,
              );
              expect(theme.colorScheme.brightness, Brightness.dark);
              expect(theme.colorScheme.primary, WasanaColors.champagneGold);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });
  });

  group('Reusable Design System Widgets', () {
    testWidgets('PrimaryButton triggers tap and respects loading state', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          WasanaTheme.customerTheme,
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                PrimaryButton(
                  label: 'Simpan Data',
                  onPressed: () => tapped = true,
                ),
                const SizedBox(height: 12),
                const PrimaryButton(
                  label: 'Memproses',
                  isLoading: true,
                  onPressed: null,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Simpan Data'));
      await tester.pump();
      expect(tapped, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('AppCard renders child and responds to tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          WasanaTheme.customerTheme,
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppCard(
              onTap: () => tapped = true,
              child: const Text('Konten Kartu WASANA'),
            ),
          ),
        ),
      );

      expect(find.text('Konten Kartu WASANA'), findsOneWidget);
      await tester.tap(find.text('Konten Kartu WASANA'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('StatusBadge renders all 7 booking statuses cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          WasanaTheme.adminTheme,
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BookingStatus.values
                  .map((status) => StatusBadge(status: status))
                  .toList(growable: false),
            ),
          ),
        ),
      );

      for (final status in BookingStatus.values) {
        expect(find.text(status.label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'PackageCard, PasswordField, EmptyState, ErrorState, ConfirmationDialog render without overflow on 320px width',
      (tester) async {
        tester.view.physicalSize = const Size(320, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        const samplePackage = PackageModel(
          id: 1,
          name: 'Paket Aruna Wedding Organizer Sangat Panjang Namanya',
          slug: 'paket-aruna',
          description: 'Koordinasi inti akad dan resepsi.',
          price: 1500000,
          crewCount: 4,
          features: <PackageFeatureModel>[
            PackageFeatureModel(
              id: 1,
              featureName: 'MC (Master of Ceremony)',
              sortOrder: 1,
            ),
            PackageFeatureModel(id: 2, featureName: 'Qori', sortOrder: 2),
            PackageFeatureModel(
              id: 3,
              featureName: 'Wedding Content Creator (WCC)',
              sortOrder: 3,
            ),
            PackageFeatureModel(
              id: 4,
              featureName: 'Wedding Planner',
              sortOrder: 4,
            ),
          ],
        );

        var retried = false;
        var confirmed = false;
        var viewedDetail = false;
        var booked = false;

        await tester.pumpWidget(
          _wrapWithTheme(
            WasanaTheme.customerTheme,
            SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: <Widget>[
                  const SectionHeader(
                    title: 'Paket Pilihan',
                    subtitle: 'Ringkasan layanan tersedia',
                    actionLabel: 'Lihat Semua',
                  ),
                  const SizedBox(height: 8),
                  PackageCard(
                    packageItem: samplePackage,
                    badgeText: 'Populer',
                    onViewDetail: () => viewedDetail = true,
                    onBook: () => booked = true,
                  ),
                  const SizedBox(height: 12),
                  const PasswordField(label: 'Password Akun'),
                  const SizedBox(height: 12),
                  const ProfileAvatar(name: 'Aulia Putri'),
                  const AppDivider(label: 'atau'),
                  const EmptyState(
                    title: 'Belum Ada Data',
                    message: 'Daftar masih kosong.',
                  ),
                  ErrorState(
                    message: 'Tidak dapat terhubung ke server.',
                    onRetry: () => retried = true,
                  ),
                  Builder(
                    builder: (context) => SecondaryButton(
                      label: 'Buka Konfirmasi',
                      onPressed: () async {
                        confirmed = await showWasanaConfirmationDialog(
                          context: context,
                          title: 'Konfirmasi Aksi',
                          message: 'Lanjutkan tindakan ini?',
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Mulai dari Rp1.500.000'), findsOneWidget);
        expect(find.text('+1 fasilitas lainnya'), findsOneWidget);
        expect(find.text('AP'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(PackageCard),
            matching: find.byType(PackageHeaderPhoto),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(PackageHeaderPhoto),
            matching: find.byType(ShaderMask),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(PackageCard),
            matching: find.text('Lihat Detail'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(PackageCard),
            matching: find.text('Booking'),
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Lihat Detail'));
        await tester.pump();
        expect(viewedDetail, isTrue);

        await tester.tap(find.text('Booking'));
        await tester.pump();
        expect(booked, isTrue);

        await tester.ensureVisible(find.byTooltip('Tampilkan password'));
        await tester.tap(find.byTooltip('Tampilkan password'));
        await tester.pump();
        expect(find.byTooltip('Sembunyikan password'), findsOneWidget);

        await tester.ensureVisible(find.text('Coba Lagi'));
        await tester.tap(find.text('Coba Lagi'));
        await tester.pump();
        expect(retried, isTrue);

        await tester.ensureVisible(find.text('Buka Konfirmasi'));
        await tester.tap(find.text('Buka Konfirmasi'));
        await tester.pumpAndSettle();
        expect(find.text('Konfirmasi Aksi'), findsOneWidget);

        await tester.tap(find.text('Ya, Lanjutkan'));
        await tester.pumpAndSettle();
        expect(confirmed, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
