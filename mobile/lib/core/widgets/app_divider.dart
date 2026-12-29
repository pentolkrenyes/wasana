import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Garis pemisah tipis yang dapat memuat teks label di tengah.
class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.label,
    this.verticalSpacing = WasanaSpacing.md,
  });

  final String? label;
  final double verticalSpacing;

  @override
  Widget build(BuildContext context) {
    final color =
        Theme.of(context).dividerTheme.color ??
        Theme.of(context).colorScheme.outline;

    if (label == null || label!.trim().isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: verticalSpacing),
        child: Divider(color: color, height: 1, thickness: 1),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalSpacing),
      child: Row(
        children: <Widget>[
          Expanded(child: Divider(color: color, height: 1, thickness: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WasanaSpacing.sm),
            child: Text(label!, style: Theme.of(context).textTheme.labelSmall),
          ),
          Expanded(child: Divider(color: color, height: 1, thickness: 1)),
        ],
      ),
    );
  }
}
