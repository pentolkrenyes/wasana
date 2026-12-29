import '../../../core/network/api_client.dart';
import '../../../shared/models/user_model.dart';

/// Hasil response autentikasi dari `/api/v1/login` dan `/api/v1/register`.
class AuthPayload {
  const AuthPayload({required this.user, this.token, this.expiresAt});

  final UserModel user;
  final String? token;
  final String? expiresAt;
}

/// Sumber data jarak jauh untuk autentikasi Sanctum & manajemen profil.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthPayload> login({
    required String identifier,
    required String password,
    String deviceName = 'wasana-mobile',
  }) async {
    final response = await _apiClient.post<AuthPayload>(
      '/login',
      data: <String, dynamic>{
        'identifier': identifier.trim(),
        'password': password,
        'device_name': deviceName,
      },
      decoder: _decodeAuthPayload,
    );
    return response.data;
  }

  Future<AuthPayload> register({
    required String name,
    required String phone,
    String? email,
    required String password,
    required String passwordConfirmation,
    String deviceName = 'wasana-mobile',
  }) async {
    final cleanEmail = email?.trim();
    final response = await _apiClient.post<AuthPayload>(
      '/register',
      data: <String, dynamic>{
        'name': name.trim(),
        'phone': phone.trim(),
        'email': (cleanEmail == null || cleanEmail.isEmpty) ? null : cleanEmail,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': deviceName,
      },
      decoder: _decodeAuthPayload,
    );
    return response.data;
  }

  Future<UserModel> getProfile() async {
    final response = await _apiClient.get<UserModel>(
      '/profile',
      decoder: _decodeUserFromEnvelope,
    );
    return response.data;
  }

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
    String? email,
  }) async {
    final cleanEmail = email?.trim();
    final response = await _apiClient.put<UserModel>(
      '/profile',
      data: <String, dynamic>{
        'name': name.trim(),
        'phone': phone.trim(),
        'email': (cleanEmail == null || cleanEmail.isEmpty) ? null : cleanEmail,
      },
      decoder: _decodeUserFromEnvelope,
    );
    return response.data;
  }

  Future<String> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _apiClient.post<void>(
      '/change-password',
      data: <String, dynamic>{
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      decoder: (_) {},
    );
    return response.message.isNotEmpty
        ? response.message
        : 'Password berhasil diperbarui';
  }

  Future<void> logout() async {
    await _apiClient.post<void>('/logout', decoder: (_) {});
  }

  static AuthPayload _decodeAuthPayload(dynamic rawData) {
    final map = rawData is Map<String, dynamic>
        ? rawData
        : Map<String, dynamic>.from(rawData as Map);
    final rawUser = map['user'];
    final userMap = rawUser is Map<String, dynamic>
        ? rawUser
        : Map<String, dynamic>.from(rawUser as Map);

    return AuthPayload(
      user: UserModel.fromJson(userMap),
      token: map['token']?.toString(),
      expiresAt: map['expires_at']?.toString(),
    );
  }

  static UserModel _decodeUserFromEnvelope(dynamic rawData) {
    final map = rawData is Map<String, dynamic>
        ? rawData
        : Map<String, dynamic>.from(rawData as Map);
    final rawUser = map['user'] ?? map;
    final userMap = rawUser is Map<String, dynamic>
        ? rawUser
        : Map<String, dynamic>.from(rawUser as Map);
    return UserModel.fromJson(userMap);
  }
}
