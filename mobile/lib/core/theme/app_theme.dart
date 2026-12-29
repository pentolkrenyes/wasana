import 'package:material_ui/material_ui.dart';

import 'admin_theme.dart';
import 'customer_theme.dart';

export 'admin_theme.dart';
export 'app_colors.dart';
export 'app_radii.dart';
export 'app_spacing.dart';
export 'app_typography.dart';
export 'customer_theme.dart';

/// Fasad terpusat untuk mengakses Theme WASANA Mobile.
class WasanaTheme {
  const WasanaTheme._();

  static ThemeData get customerTheme => CustomerTheme.theme;

  static ThemeData get adminTheme => AdminTheme.theme;

  /// Alias kompatibilitas dengan template Phase 1.
  static ThemeData get lightTheme => customerTheme;
}
