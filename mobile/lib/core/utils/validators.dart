/// Utilitas validasi form dan normalisasi input pengguna WASANA Mobile.
///
/// Validasi client-side berfungsi mempercepat UX; validasi final tetap berada
/// pada backend Laravel API.
class Validators {
  const Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? requiredField(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldLabel wajib diisi';
    }
    return null;
  }

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    if (trimmed.length < 2) {
      return 'Nama minimal 2 karakter';
    }
    return null;
  }

  /// Menormalisasi nomor telepon Indonesia ke format `628...` sesuai backend.
  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (digits.startsWith('8')) {
      digits = '62$digits';
    }
    return digits;
  }

  static String? phoneNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nomor WhatsApp wajib diisi';
    }
    final normalized = normalizePhone(trimmed);
    if (!RegExp(r'^628[0-9]{7,13}$').hasMatch(normalized)) {
      return 'Nomor WhatsApp tidak valid (contoh: 081234567890)';
    }
    return null;
  }

  static String? email(String? value, {bool isRequired = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isRequired ? 'Email wajib diisi' : null;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password wajib diisi';
    }
    if (raw.length < 8) {
      return 'Password minimal 8 karakter';
    }
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(raw);
    final hasDigit = RegExp(r'[0-9]').hasMatch(raw);
    if (!hasLetter || !hasDigit) {
      return 'Password wajib mengandung huruf dan angka';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (raw != originalPassword) {
      return 'Konfirmasi password tidak cocok';
    }
    return null;
  }
}
