import '../../../core/storage/secure_storage_service.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/models/user_model.dart';
import 'auth_remote_data_source.dart';

/// Hasil operasi registrasi yang mendukung token langsung maupun login terpisah.
class RegistrationOutcome {
  const RegistrationOutcome({required this.user, this.token});

  final UserModel user;
  final String? token;

  bool get hasAuthenticatedSession => token != null && token!.trim().isNotEmpty;
}

/// Repository autentikasi customer & sesi akun berbasis Sanctum.
class AuthRepository {
  AuthRepository({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService storageService,
  }) : _remote = remoteDataSource,
       _storage = storageService;

  final AuthRemoteDataSource _remote;
  final SecureStorageService _storage;

  /// Melakukan login, menyimpan token aman, lalu memverifikasi profil dari `/profile`.
  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final trimmed = identifier.trim();
    final normalizedIdentifier = trimmed.contains('@')
        ? trimmed.toLowerCase()
        : (Validators.normalizePhone(trimmed).isNotEmpty
              ? Validators.normalizePhone(trimmed)
              : trimmed);

    final payload = await _remote.login(
      identifier: normalizedIdentifier,
      password: password,
    );

    final token = payload.token?.trim();
    if (token == null || token.isEmpty) {
      throw StateError('Token akses tidak tersedia dari respons login.');
    }

    await _storage.saveSession(token: token, user: payload.user);

    try {
      final verifiedUser = await _remote.getProfile();
      await _storage.writeUser(verifiedUser);
      return verifiedUser;
    } catch (_) {
      // Tetap gunakan objek user terautentikasi bila fetch ulang profil gagal sementara,
      // sementara error 401 akan dibersihkan oleh AuthTokenInterceptor.
      return payload.user;
    }
  }

  Future<RegistrationOutcome> register({
    required String name,
    required String phone,
    String? email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final payload = await _remote.register(
      name: name,
      phone: normalizedPhone,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    final token = payload.token?.trim();
    if (token != null && token.isNotEmpty) {
      await _storage.saveSession(token: token, user: payload.user);
    }

    return RegistrationOutcome(
      user: payload.user,
      token: (token == null || token.isEmpty) ? null : token,
    );
  }

  Future<String?> readStoredToken() => _storage.readToken();

  Future<UserModel?> readStoredUser() => _storage.readUser();

  Future<UserModel> fetchProfile() async {
    final user = await _remote.getProfile();
    await _storage.writeUser(user);
    return user;
  }

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
    String? email,
  }) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final updatedUser = await _remote.updateProfile(
      name: name,
      phone: normalizedPhone,
      email: email,
    );
    await _storage.writeUser(updatedUser);
    return updatedUser;
  }

  Future<String> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _remote.changePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  Future<void> logout() async {
    try {
      final token = await _storage.readToken();
      if (token != null && token.trim().isNotEmpty) {
        await _remote.logout();
      }
    } finally {
      await _storage.clearSession();
    }
  }

  Future<void> clearLocalSession() => _storage.clearSession();
}
