import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/profile_avatar.dart';
import '../../../../shared/widgets/placeholder_page.dart';
import '../../../auth/presentation/auth_session_provider.dart';

/// Placeholder profil admin (`/admin/profile`) untuk PHASE 9.
class AdminProfilePlaceholderScreen extends ConsumerWidget {
  const AdminProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).user;
    final theme = Theme.of(context);
    final displayName = user?.name ?? 'Admin WASANA';

    return PlaceholderFeaturePage(
      appBarTitle: 'Profil Admin',
      sectionTitle: 'Pengaturan Akun Admin',
      description:
          'Pembaruan profil admin, ubah password terenkripsi, dan logout aman '
          'akan diaktifkan pada PHASE 9.',
      phaseLabel: 'PHASE 7 FOUNDATION • ADMIN PROFIL',
      icon: Icons.admin_panel_settings_outlined,
      plannedFeatures: const <String>[
        'Melihat informasi akun admin aktif (`GET /api/v1/profile`).',
        'Ubah password dengan verifikasi password lama.',
        'Logout dan pencabutan token Sanctum.',
      ],
      extraContent: AppCard(
        child: Row(
          children: <Widget>[
            ProfileAvatar(name: displayName, radius: 26),
            const SizedBox(width: WasanaSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(displayName, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    user != null
                        ? '${user.email ?? user.phone} • ${user.roleLabel ?? user.role.label}'
                        : 'Sesi admin belum terhubung (siap pada PHASE 9)',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
