import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../features/auth/presentation/auth_session_provider.dart';

/// Durasi tampilan splash screen agar mudah diatur maupun dipercepat pada test.
final splashDurationProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 550),
);

/// Provider base URL API terpusat yang membaca `--dart-define=API_BASE_URL`.
final apiBaseUrlProvider = Provider<String>((ref) => AppConfig.apiBaseUrl);

/// Klien HTTP Dio terpusat yang sudah terpasang interceptor token & pemetaan error.
final apiClientProvider = Provider<ApiClient>((ref) {
  final storageService = ref.watch(secureStorageServiceProvider);
  final baseUrl = ref.watch(apiBaseUrlProvider);

  return ApiClient(
    storageService: storageService,
    baseUrl: baseUrl,
    onUnauthorized: () => ref.read(authSessionProvider.notifier).clearSession(),
  );
});
