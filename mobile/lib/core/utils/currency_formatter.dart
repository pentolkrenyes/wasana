import 'package:intl/intl.dart';

/// Utilitas pemformatan nilai mata uang Rupiah untuk WASANA Mobile.
///
/// Format standar: `Rp1.500.000` (tanpa desimal dan tanpa spasi setelah `Rp`).
class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _thousandFormatter = NumberFormat('#,##0', 'id_ID');

  /// Mengubah nilai nominal integer Rupiah ke format tampilan `Rp1.500.000`.
  static String formatRupiah(int amount) {
    if (amount < 0) {
      return '-Rp${_thousandFormatter.format(amount.abs())}';
    }
    return 'Rp${_thousandFormatter.format(amount)}';
  }

  /// Varian nullable untuk data API opsional.
  static String formatRupiahOrDash(int? amount) {
    if (amount == null) {
      return '-';
    }
    return formatRupiah(amount);
  }
}
