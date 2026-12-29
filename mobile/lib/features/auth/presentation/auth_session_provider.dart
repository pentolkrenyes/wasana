import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_storage_service.dart';
import '../../../shared/models/user_model.dart';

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

/// Provider pusat penyedia [SecureStorageService] untuk sesi token.
final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

/// Notifier sesi autentikasi yang menjadi sumber kebenaran routing guard.
///
/// Pada PHASE 8 akan terhubung penuh dengan endpoint login, register,
/// profile, dan logout Laravel Sanctum.
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() => const AuthSessionState.initializing();

  /// Membaca sesi lokal tersimpan dari Secure Storage saat startup splash.
  Future<void> restoreSession({bool force = false}) async {
    if (state.status != AuthStatus.initializing && !force) {
      return;
    }

    try {
      final storage = ref.read(secureStorageServiceProvider);
      final token = await storage.readToken();
      final user = await storage.readUser();

      if (token == null || user == null) {
        if (token != null || user != null) {
          await storage.clearSession();
        }
        state = const AuthSessionState.unauthenticated();
        return;
      }

      state = AuthSessionState.authenticated(user);
    } catch (_) {
      state = const AuthSessionState.unauthenticated();
    }
  }

  /// Menyimpan sesi pengguna setelah autentikasi berhasil (digunakan di PHASE 8).
  Future<void> setAuthenticatedSession({
    required String token,
    required UserModel user,
  }) async {
    await ref
        .read(secureStorageServiceProvider)
        .saveSession(token: token, user: user);
    state = AuthSessionState.authenticated(user);
  }

  /// Membersihkan sesi lokal ketika logout atau menerima HTTP `401`.
  Future<void> clearSession() async {
    await ref.read(secureStorageServiceProvider).clearSession();
    state = const AuthSessionState.unauthenticated();
  }
}

final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
      AuthSessionNotifier.new,
    );
