import 'dart:math';

/// Generator UUID v4 acak berbasis [Random.secure] untuk `Idempotency-Key`.
class UuidGenerator {
  const UuidGenerator._();

  static final Random _secureRandom = Random.secure();

  static String v4() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    // Versi 4 (0100) & varian RFC 4122 (10xx)
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }
}
