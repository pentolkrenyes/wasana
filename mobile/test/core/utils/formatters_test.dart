import 'package:flutter_test/flutter_test.dart';
import 'package:wasana_mobile/core/utils/currency_formatter.dart';
import 'package:wasana_mobile/core/utils/date_formatter.dart';
import 'package:wasana_mobile/core/utils/validators.dart';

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
    });
  });

  group('Validators', () {
    test('normalizes and validates Indonesian WhatsApp numbers', () {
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
  });
}
