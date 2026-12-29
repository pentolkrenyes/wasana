import 'package:flutter_test/flutter_test.dart';
import 'package:wasana_mobile/core/utils/currency_formatter.dart';
import 'package:wasana_mobile/core/utils/date_formatter.dart';
import 'package:wasana_mobile/core/utils/uuid_generator.dart';
import 'package:wasana_mobile/core/utils/validators.dart';
import 'package:wasana_mobile/core/utils/whatsapp_launcher.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats official WASANA package prices to Rupiah correctly', () {
      expect(CurrencyFormatter.formatRupiah(1500000), 'Rp1.500.000');
      expect(CurrencyFormatter.formatRupiah(2000000), 'Rp2.000.000');
      expect(CurrencyFormatter.formatRupiah(2500000), 'Rp2.500.000');
      expect(CurrencyFormatter.formatRupiah(0), 'Rp0');
      expect(CurrencyFormatter.formatRupiah(-50000), '-Rp50.000');
      expect(CurrencyFormatter.formatRupiahOrDash(null), '-');
    });
  });

  group('DateFormatter', () {
    test('formats API calendar date without shifting calendar day', () {
      expect(DateFormatter.formatApiDate('2027-06-20'), '20 Juni 2027');
      expect(
        DateFormatter.formatApiDate('2027-06-20', includeWeekday: true),
        'Minggu, 20 Juni 2027',
      );
      expect(DateFormatter.formatApiDate('invalid-date'), '-');
      expect(DateFormatter.formatApiDate('2027-02-30'), '-');
    });

    test('converts UTC and ISO timestamps explicitly to Asia/Jakarta WIB', () {
      // 2026-12-29 17:30 UTC == 2026-12-30 00:30 WIB (UTC+7)
      expect(
        DateFormatter.formatTimestampWib('2026-12-29T17:30:00Z'),
        '30 Des 2026, 00:30 WIB',
      );
      expect(
        DateFormatter.formatTimestampWib('2026-12-29T12:15:00+07:00'),
        '29 Des 2026, 12:15 WIB',
      );
      expect(DateFormatter.formatEventTime('09:00:00'), '09:00 WIB');
      expect(DateFormatter.toApiDate(DateTime(2027, 8, 5)), '2027-08-05');
      expect(
        DateFormatter.todayInJakarta(DateTime.utc(2026, 12, 29, 17, 30)),
        DateTime(2026, 12, 30),
      );
    });
  });

  group('Validators, UUID & WhatsAppLauncher', () {
    test('normalizes and validates Indonesian WhatsApp numbers and forms', () {
      expect(Validators.normalizePhone('0812-3456-7890'), '6281234567890');
      expect(Validators.normalizePhone('+62 858 6975 7356'), '6285869757356');
      expect(Validators.normalizePhone('81234567890'), '6281234567890');

      expect(Validators.phoneNumber('081234567890'), isNull);
      expect(Validators.phoneNumber('12345'), isNotNull);
      expect(Validators.email('calon@example.com'), isNull);
      expect(Validators.email('', isRequired: false), isNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.password('SecretPass123'), isNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
      expect(
        Validators.confirmPassword('SecretPass123', 'SecretPass123'),
        isNull,
      );
      expect(
        Validators.confirmPassword('Mismatch123', 'SecretPass123'),
        isNotNull,
      );
    });

    test('generates valid UUID v4 and encoded WhatsApp URIs', () {
      final uuid1 = UuidGenerator.v4();
      final uuid2 = UuidGenerator.v4();
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(uuid1),
        isTrue,
      );
      expect(uuid1, isNot(uuid2));

      final uri = WhatsAppLauncher.buildUri(
        rawPhoneNumber: '0858 6975 7356',
        message: 'Halo WASANA & tim',
      );
      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/6285869757356');
      expect(uri.queryParameters['text'], 'Halo WASANA & tim');
    });
  });
}
