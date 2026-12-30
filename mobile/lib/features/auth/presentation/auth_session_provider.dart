import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/network/api_exceptions.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../shared/models/user_model.dart';
import '../data/auth_remote_data_source.dart';
import '../data/auth_repository.dart';

/// Status sesi autentikasi aplikasi WASANA Mobile.
enum AuthStatus { initializing, unauthenticated, authenticated }

class AuthSessionState {
  const AuthSessionState({required this.status, this.user});

  const AuthSessionState.initializing()
    : status = AuthStatus.initializing,
      user = null;

  const AuthSessionState.unauthenticated()
    : status = AuthStatus.unauthenticated,
      user = null;

  const AuthSessionState.authenticated(UserModel user)
    : this(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final UserModel? user;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;
  bool get isAdmin => isAuthenticated && user!.isAdmin;
  bool get isCustomer => isAuthenticated && user!.isCustomer;
  UserRole? get role => user?.role;
}

/// Provider penyedia [SecureStorageService] untuk token & metadata user.
final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    storageService: ref.watch(secureStorageServiceProvider),
  ),
);

/// Notifier sesi autentikasi yang menjadi sumber kebenaran routing guard.
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() => const AuthSessionState.initializing();

  /// Memulihkan sesi dari Secure Storage lalu memverifikasi token via `/profile`.
  Future<void> restoreSession({bool force = false}) async {
    if (state.status != AuthStatus.initializing && !force) {
      return;
    }

    try {
      final repository = ref.read(authRepositoryProvider);
      final token = await repository.readStoredToken();
      if (token == null || token.trim().isEmpty) {
        await repository.clearLocalSession();
        state = const AuthSessionState.unauthenticated();
        return;
      }

      final cachedUser = await repository.readStoredUser();

      try {
        final verifiedUser = await repository.fetchProfile();
        state = AuthSessionState.authenticated(verifiedUser);
      } on ApiException catch (error) {
        if (error.isUnauthorized || error.statusCode == 403) {
          try {
            await repository.clearLocalSession();
          } catch (_) {}
          state = const AuthSessionState.unauthenticated();
        } else if ((error.isNetworkError || error.isTimeout) &&
            cachedUser != null) {
          state = AuthSessionState.authenticated(cachedUser);
        } else {
          try {
            await repository.clearLocalSession();
          } catch (_) {}
          state = const AuthSessionState.unauthenticated();
        }
      }
    } catch (_) {
      state = const AuthSessionState.unauthenticated();
    }
  }

  /// Login menggunakan email atau nomor WhatsApp lalu menyimpan sesi aktif.
  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final user = await ref
        .read(authRepositoryProvider)
        .login(identifier: identifier, password: password);
    state = AuthSessionState.authenticated(user);
    return user;
  }

  /// Registrasi customer baru dan langsung menerapkan sesi jika token diberikan.
  Future<RegistrationOutcome> register({
    required String name,
    required String phone,
    String? email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final outcome = await ref
        .read(authRepositoryProvider)
        .register(
          name: name,
          phone: phone,
          email: email,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );
    if (outcome.hasAuthenticatedSession) {
      state = AuthSessionState.authenticated(outcome.user);
    }
    return outcome;
  }

  /// Mengambil ulang profil terkini dari `GET /api/v1/profile`.
  Future<UserModel> refreshProfile() async {
    final updated = await ref.read(authRepositoryProvider).fetchProfile();
    state = AuthSessionState.authenticated(updated);
    return updated;
  }

  /// Memperbarui profil akun melalui `PUT /api/v1/profile`.
  Future<UserModel> updateProfile({
    required String name,
    required String phone,
    String? email,
  }) async {
    final updated = await ref
        .read(authRepositoryProvider)
        .updateProfile(name: name, phone: phone, email: email);
    state = AuthSessionState.authenticated(updated);
    return updated;
  }

  /// Mengubah password melalui `POST /api/v1/change-password`.
  Future<String> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return ref
        .read(authRepositoryProvider)
        .changePassword(
          currentPassword: currentPassword,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );
  }

  /// Mencabut token Sanctum dan membersihkan seluruh state sesi lokal.
  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      state = const AuthSessionState.unauthenticated();
    }
  }

  /// Membersihkan sesi lokal secara langsung (mis. saat interceptor menerima HTTP 401).
  Future<void> clearSession() async {
    try {
      await ref.read(authRepositoryProvider).clearLocalSession();
    } finally {
      state = const AuthSessionState.unauthenticated();
    }
  }

  /// Helper pengujian / sinkronisasi langsung bila sesi diberikan di luar login form.
  Future<void> setAuthenticatedSession({
    required String token,
    required UserModel user,
  }) async {
    await ref
        .read(secureStorageServiceProvider)
        .saveSession(token: token, user: user);
    state = AuthSessionState.authenticated(user);
  }
}

final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
      AuthSessionNotifier.new,
    );
