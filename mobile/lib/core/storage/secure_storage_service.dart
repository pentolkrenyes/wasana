import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../shared/models/user_model.dart';

/// Layanan penyimpanan aman untuk access token Sanctum dan ringkasan sesi.
///
/// Menggunakan KeyStore terenkripsi (Android) dan Keychain (iOS).
/// Jangan pernah mencatat isi token ke log atau SharedPreferences biasa.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'wasana_access_token';
  static const String _userKey = 'wasana_auth_user';
  static const String _updateLastCheckedKey = 'wasana_update_last_checked_at';

  final FlutterSecureStorage _storage;

  Future<String?> readToken() async {
    final raw = await _storage.read(key: _tokenKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    return raw;
  }

  Future<void> writeToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<UserModel?> readUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Abaikan cache korup dan biarkan session melakukan re-validasi.
    }
    return null;
  }

  Future<void> writeUser(UserModel user) async {
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
  }

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    await Future.wait(<Future<void>>[writeToken(token), writeUser(user)]);
  }

  Future<void> clearSession() async {
    await Future.wait(<Future<void>>[
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _userKey),
    ]);
  }

  Future<DateTime?> readUpdateLastCheckedAt() async {
    try {
      final raw = await _storage.read(key: _updateLastCheckedKey);
      if (raw == null || raw.trim().isEmpty) {
        return null;
      }
      return DateTime.tryParse(raw.trim());
    } catch (_) {
      return null;
    }
  }

  Future<void> writeUpdateLastCheckedAt(DateTime timestamp) async {
    try {
      await _storage.write(
        key: _updateLastCheckedKey,
        value: timestamp.toIso8601String(),
      );
    } catch (_) {
      // Jangan mengganggu alur aplikasi bila storage sementara gagal menulis metadata waktu cek.
    }
  }
}
