import 'package:intl/intl.dart';

/// Utilitas pemformatan tanggal dan waktu Indonesia (`Asia/Jakarta`, WIB).
///
/// Dirancang agar string tanggal kalender (`YYYY-MM-DD`) tidak pernah bergeser
/// akibat perbedaan zona waktu perangkat.
class DateFormatter {
  const DateFormatter._();

  static const Duration wibOffset = Duration(hours: 7);

  static const List<String> _monthNames = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _shortMonthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _weekdayNames = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Mengurai tanggal kalender `YYYY-MM-DD` tanpa konversi zona waktu perangkat.
  static DateTime? parseDateOnly(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    final trimmed = raw.trim();
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(trimmed);
    if (match == null) {
      return null;
    }

    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final day = int.tryParse(match.group(3)!);

    if (year == null || month == null || day == null) {
      return null;
    }
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }

    final candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }

  /// Mengonversi timestamp ISO-8601 ke jam dinding WIB (`Asia/Jakarta`, UTC+7).
  static DateTime? toWibWallClock(String? isoTimestamp) {
    if (isoTimestamp == null || isoTimestamp.trim().isEmpty) {
      return null;
    }
    final parsed = DateTime.tryParse(isoTimestamp.trim());
    if (parsed == null) {
      return null;
    }
    final utcShifted = parsed.toUtc().add(wibOffset);
    return DateTime(
      utcShifted.year,
      utcShifted.month,
      utcShifted.day,
      utcShifted.hour,
      utcShifted.minute,
      utcShifted.second,
    );
  }

  /// Format tanggal panjang Indonesia: `20 Juni 2027`.
  static String formatDate(DateTime date) {
    return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
  }

  /// Format tanggal lengkap dengan nama hari: `Minggu, 20 Juni 2027`.
  static String formatDateWithDay(DateTime date) {
    final weekday = _weekdayNames[date.weekday - 1];
    return '$weekday, ${formatDate(date)}';
  }

  /// Format tanggal singkat: `20 Jun 2027`.
  static String formatShortDate(DateTime date) {
    return '${date.day} ${_shortMonthNames[date.month - 1]} ${date.year}';
  }

  /// Format string tanggal kalender API (`YYYY-MM-DD`) tanpa menggeser hari.
  static String formatApiDate(String? rawDate, {bool includeWeekday = false}) {
    final parsed = parseDateOnly(rawDate);
    if (parsed == null) {
      return '-';
    }
    return includeWeekday ? formatDateWithDay(parsed) : formatDate(parsed);
  }

  /// Format timestamp ISO-8601 menjadi waktu WIB yang terbaca: `29 Des 2026, 12:15 WIB`.
  static String formatTimestampWib(String? isoTimestamp) {
    final wib = toWibWallClock(isoTimestamp);
    if (wib == null) {
      return '-';
    }
    final timeStr = DateFormat('HH:mm').format(wib);
    return '${formatShortDate(wib)}, $timeStr WIB';
  }

  /// Memformat string jam acara (`HH:mm` atau `HH:mm:ss`) ke `09:00 WIB`.
  static String formatEventTime(String? rawTime) {
    if (rawTime == null || rawTime.trim().isEmpty) {
      return '-';
    }
    final match = RegExp(r'^(\d{2}:\d{2})').firstMatch(rawTime.trim());
    if (match == null) {
      return rawTime.trim();
    }
    return '${match.group(1)} WIB';
  }

  /// Tanggal hari ini di zona waktu bisnis `Asia/Jakarta` (tanpa komponen jam).
  static DateTime todayInJakarta([DateTime? clockUtc]) {
    final jakartaNow = (clockUtc ?? DateTime.now().toUtc()).add(wibOffset);
    return DateTime(jakartaNow.year, jakartaNow.month, jakartaNow.day);
  }

  /// Format tanggal ke string payload backend `YYYY-MM-DD`.
  static String toApiDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
}
