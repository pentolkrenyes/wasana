import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';

/// Root widget aplikasi WASANA Mobile.
class WasanaApp extends ConsumerWidget {
  const WasanaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: WasanaTheme.lightTheme,
      home: const BootstrapHomeScreen(),
    );
  }
}

/// Layar awal Phase 1 untuk memastikan shell aplikasi, theme, dan config berjalan.
class BootstrapHomeScreen extends StatelessWidget {
  const BootstrapHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: WasanaColors.primaryBlack,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: WasanaColors.champagneGold,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'W',
                            style: TextStyle(
                              color: WasanaColors.champagneGold,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        AppConstants.fullBusinessName,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          color: WasanaColors.primaryBlack,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppConstants.tagline,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: WasanaColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      _InfoRow(
                        label: 'Environment',
                        value: AppConfig.environment.name.toUpperCase(),
                      ),
                      const SizedBox(height: 8),
                      _InfoRow(
                        label: 'API Base URL',
                        value: AppConfig.apiBaseUrl,
                      ),
                      const SizedBox(height: 8),
                      const _InfoRow(
                        label: 'Zona Waktu',
                        value: AppConstants.timezone,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: WasanaColors.ivoryBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Kerangka aplikasi mobile siap. Fitur autentikasi, paket, dan booking akan dibangun pada fase berikutnya.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: WasanaColors.darkBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: WasanaColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodySmall?.copyWith(
              color: WasanaColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
