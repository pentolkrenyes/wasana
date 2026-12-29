import 'package:material_ui/material_ui.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';

/// Kartu permukaan konsisten WASANA yang otomatis menyesuaikan tema Customer & Admin.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(WasanaSpacing.md),
    this.margin = EdgeInsets.zero,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedRadius = borderRadius ?? WasanaRadii.cardRadius;
    final resolvedColor =
        backgroundColor ?? theme.cardTheme.color ?? theme.colorScheme.surface;
    final resolvedBorderColor = borderColor ?? theme.colorScheme.outline;

    return Padding(
      padding: margin,
      child: Material(
        color: resolvedColor,
        shape: RoundedRectangleBorder(
          borderRadius: resolvedRadius,
          side: BorderSide(color: resolvedBorderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                borderRadius: resolvedRadius,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}
