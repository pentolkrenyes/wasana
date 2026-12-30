import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/navigation_back_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../auth/presentation/auth_session_provider.dart';
import '../../../update/presentation/widgets/update_settings_section.dart';

/// Halaman Profil Admin (`GET /api/v1/profile`, edit profil, ubah password, logout).
class AdminProfileScreen extends ConsumerStatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  ConsumerState<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends ConsumerState<AdminProfileScreen> {
  bool _isRefreshing = false;
  bool _isLoggingOut = false;

  Future<void> _refreshProfile() async {
    setState(() => _isRefreshing = true);
    try {
      await ref.read(authSessionProvider.notifier).refreshProfile();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showWasanaConfirmationDialog(
      context: context,
      title: 'Keluar dari Akun Admin',
      message:
          'Apakah Anda yakin ingin keluar dari sesi panel admin WASANA ini?',
      confirmLabel: 'Ya, Keluar',
      isDestructive: true,
    );

    if (!confirmed || !mounted) {
      return;
    }

    setState(() => _isLoggingOut = true);
    await ref.read(authSessionProvider.notifier).logout();
    if (mounted) {
      setState(() => _isLoggingOut = false);
      ref.read(guestEnteredFromWelcomeProvider.notifier).clear();
      context.go(AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider).user;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil Admin')),
        body: const SafeArea(
          child: LoadingWidget(message: 'Memuat data akun admin...'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Admin'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Segarkan Profil',
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
            onPressed: _isRefreshing ? null : _refreshProfile,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: _refreshProfile,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(WasanaSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: WasanaSpacing.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      padding: const EdgeInsets.all(WasanaSpacing.lg),
                      child: Column(
                        children: <Widget>[
                          ProfileAvatar(name: user.name, radius: 32),
                          const SizedBox(height: WasanaSpacing.sm),
                          Text(
                            user.name,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: WasanaSpacing.sm,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: WasanaColors.adminSurfaceElevated,
                              borderRadius: WasanaRadii.badgeRadius,
                              border: Border.all(
                                color: WasanaColors.champagneGold,
                              ),
                            ),
                            child: Text(
                              'Role: Admin WASANA',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: WasanaColors.champagneGoldLight,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const AppDivider(),
                          _AdminProfileInfoRow(
                            icon: Icons.phone_outlined,
                            label: 'Nomor WhatsApp',
                            value: user.phone,
                          ),
                          _AdminProfileInfoRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: user.email ?? 'Belum diisi',
                          ),
                          _AdminProfileInfoRow(
                            icon: Icons.event_note_outlined,
                            label: 'Terdaftar Sejak',
                            value: DateFormatter.formatTimestampWib(
                              user.createdAt,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            leading: const Icon(Icons.edit_outlined),
                            title: const Text('Edit Profil'),
                            subtitle: const Text(
                              'Perbarui nama, nomor WhatsApp, atau email',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                context.push(AppRoutes.adminProfileEdit),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.lock_outline_rounded),
                            title: const Text('Ubah Password'),
                            subtitle: const Text(
                              'Perbarui password keamanan akun admin',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                context.push(AppRoutes.adminChangePassword),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            AppConstants.fullBusinessName,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppConstants.tagline,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: WasanaSpacing.xs),
                          Text(
                            'Zona waktu operasional: ${AppConstants.timezone} • '
                            'WhatsApp: ${AppConstants.whatsappDisplay}',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                    const UpdateSettingsSection(),
                    const SizedBox(height: WasanaSpacing.lg),
                    OutlineButton(
                      label: 'Keluar Akun Admin',
                      icon: Icons.logout_rounded,
                      isLoading: _isLoggingOut,
                      onPressed: _isLoggingOut ? null : _confirmLogout,
                    ),
                    const SizedBox(height: WasanaSpacing.md),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminProfileInfoRow extends StatelessWidget {
  const _AdminProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: WasanaColors.champagneGold),
          const SizedBox(width: WasanaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: theme.textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
