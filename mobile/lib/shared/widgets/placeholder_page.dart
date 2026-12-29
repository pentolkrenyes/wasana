import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/outline_button.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_header.dart';

/// Halaman placeholder terstruktur untuk rute yang siap diintegrasikan pada
/// fase implementasi berikutnya (PHASE 8 Customer & PHASE 9 Admin).
///
/// Tidak menampilkan data palsu atau tombol bisnis palsu.
class PlaceholderFeaturePage extends StatelessWidget {
  const PlaceholderFeaturePage({
    required this.appBarTitle,
    required this.sectionTitle,
    required this.description,
    required this.phaseLabel,
    required this.icon,
    super.key,
    this.plannedFeatures = const <String>[],
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.extraContent,
  });

  final String appBarTitle;
  final String sectionTitle;
  final String description;
  final String phaseLabel;
  final IconData icon;
  final List<String> plannedFeatures;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final Widget? extraContent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(WasanaSpacing.md),
              child: Align(
                alignment: Alignment.topCenter,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? WasanaColors.adminSurfaceElevated
                                        : WasanaColors.champagneGoldSoft,
                                    borderRadius: BorderRadius.circular(
                                      WasanaRadii.md,
                                    ),
                                    border: Border.all(
                                      color: WasanaColors.champagneGold
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: WasanaColors.champagneGold,
                                  ),
                                ),
                                const SizedBox(width: WasanaSpacing.sm),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: WasanaSpacing.sm,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? WasanaColors.darkBrown
                                          : WasanaColors.ivoryBackground,
                                      borderRadius: WasanaRadii.badgeRadius,
                                      border: Border.all(
                                        color: theme.colorScheme.outline,
                                      ),
                                    ),
                                    child: Text(
                                      phaseLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: isDark
                                                ? WasanaColors
                                                      .champagneGoldLight
                                                : WasanaColors.darkBrown,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: WasanaSpacing.md),
                            SectionHeader(
                              title: sectionTitle,
                              subtitle: description,
                            ),
                            if (plannedFeatures.isNotEmpty) ...<Widget>[
                              const SizedBox(height: WasanaSpacing.md),
                              ...plannedFeatures.map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      const Padding(
                                        padding: EdgeInsets.only(top: 3),
                                        child: Icon(
                                          Icons.fiber_manual_record,
                                          size: 8,
                                          color: WasanaColors.champagneGold,
                                        ),
                                      ),
                                      const SizedBox(width: WasanaSpacing.xs),
                                      Expanded(
                                        child: Text(
                                          item,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (primaryActionLabel != null &&
                                onPrimaryAction != null) ...<Widget>[
                              const SizedBox(height: WasanaSpacing.lg),
                              PrimaryButton(
                                label: primaryActionLabel!,
                                onPressed: onPrimaryAction,
                              ),
                            ],
                            if (secondaryActionLabel != null &&
                                onSecondaryAction != null) ...<Widget>[
                              const SizedBox(height: WasanaSpacing.sm),
                              OutlineButton(
                                label: secondaryActionLabel!,
                                onPressed: onSecondaryAction,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (extraContent != null) ...<Widget>[
                        const SizedBox(height: WasanaSpacing.md),
                        extraContent!,
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
