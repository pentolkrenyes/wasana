import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/auth_session_provider.dart';
import 'app_router.dart';

/// Root widget aplikasi WASANA Mobile dengan GoRouter dan tema adaptif role.
class WasanaApp extends ConsumerWidget {
  const WasanaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final authState = ref.watch(authSessionProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: authState.isAdmin
          ? WasanaTheme.adminTheme
          : WasanaTheme.customerTheme,
      darkTheme: WasanaTheme.adminTheme,
      themeMode: authState.isAdmin ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
