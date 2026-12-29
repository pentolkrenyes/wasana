import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/section_header.dart';

/// Placeholder Dashboard Admin (`/admin/dashboard`).
///
/// Seluruh kartu statistik menampilkan penanda eksplisit belum terhubung API
/// (siap diisi agregasi nyata dari `GET /api/v1/admin/dashboard` di PHASE 9).
class AdminDashboardPlaceholderScreen extends StatelessWidget {
  const AdminDashboardPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Admin')),
      body: SafeArea(
        child: SingleChildScrollView(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: WasanaSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: WasanaColors.darkBrown,
                            borderRadius: WasanaRadii.badgeRadius,
                            border: Border.all(
                              color: WasanaColors.champagneGold.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          child: Text(
                            'PHASE 7 FOUNDATION • ADMIN CONSOLE',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: WasanaColors.champagneGoldLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: WasanaSpacing.sm),
                        const SectionHeader(
                          title: 'Ringkasan Operasional WASANA',
                          subtitle:
                              'Statistik di bawah masih berupa placeholder dan '
                              'akan memuat data nyata dari `/api/v1/admin/dashboard` '
                              'pada PHASE 9.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: WasanaSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 560 ? 2 : 1;
                      final spacing = WasanaSpacing.sm;
                      final itemWidth = columns == 1
                          ? constraints.maxWidth
                          : (constraints.maxWidth - spacing) / 2;

                      const items = <_PlaceholderStatSpec>[
                        _PlaceholderStatSpec(
                          label: 'Total Booking',
                          icon: Icons.event_note_outlined,
                          note: 'Menunggu koneksi API (PHASE 9)',
                        ),
                        _PlaceholderStatSpec(
                          label: 'Acara Mendatang (Confirmed)',
                          icon: Icons.event_available_outlined,
                          note: 'Menunggu koneksi API (PHASE 9)',
                        ),
                        _PlaceholderStatSpec(
                          label: 'Paket Aktif',
                          icon: Icons.inventory_2_outlined,
                          note: 'Menunggu koneksi API (PHASE 9)',
                        ),
                        _PlaceholderStatSpec(
                          label: 'Total Klien Terdaftar',
                          icon: Icons.people_outline_rounded,
                          note: 'Menunggu koneksi API (PHASE 9)',
                        ),
                      ];

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: items
                            .map(
                              (spec) => SizedBox(
                                width: itemWidth,
                                child: AppCard(
                                  child: Row(
                                    children: <Widget>[
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color:
                                              WasanaColors.adminSurfaceElevated,
                                          borderRadius: BorderRadius.circular(
                                            WasanaRadii.md,
                                          ),
                                          border: Border.all(
                                            color: WasanaColors.champagneGold
                                                .withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Icon(
                                          spec.icon,
                                          color: WasanaColors.champagneGold,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: WasanaSpacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              spec.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelLarge,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '--',
                                              style:
                                                  WasanaTypography.priceStyle(
                                                    context,
                                                    fontSize: 20,
                                                    color: WasanaColors
                                                        .champagneGoldLight,
                                                  ),
                                            ),
                                            Text(
                                              spec.note,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderStatSpec {
  const _PlaceholderStatSpec({
    required this.label,
    required this.icon,
    required this.note,
  });

  final String label;
  final IconData icon;
  final String note;
}
