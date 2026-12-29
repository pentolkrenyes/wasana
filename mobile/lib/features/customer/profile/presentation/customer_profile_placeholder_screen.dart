import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/profile_avatar.dart';
import '../../../../shared/widgets/placeholder_page.dart';
import '../../../auth/presentation/auth_session_provider.dart';

/// Placeholder halaman Profil Customer (`/profile`).
class CustomerProfilePlaceholderScreen extends ConsumerWidget {
  const CustomerProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).user;
    final theme = Theme.of(context);
    final displayName = user?.name ?? 'Calon Pengantin WASANA';

    return PlaceholderFeaturePage(
      appBarTitle: 'Profil',
      sectionTitle: 'Akun & Preferensi',
      description:
          'Pengelolaan profil, ubah nomor WhatsApp, ganti password, dan logout '
          'Sanctum akan terhubung pada PHASE 8.',
      phaseLabel: 'PHASE 7 FOUNDATION • PROFIL CUSTOMER',
      icon: Icons.person_outline_rounded,
      plannedFeatures: const <String>[
        'Sinkronisasi data akun dari `GET /api/v1/profile`.',
        'Pembaruan profil melalui `PUT /api/v1/profile`.',
        'Pencabutan token aman saat logout via `POST /api/v1/logout`.',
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
                        ? '${user.phone} • ${user.roleLabel ?? user.role.label}'
                        : 'Sesi belum terhubung (siap pada PHASE 8)',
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
