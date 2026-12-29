import 'package:material_ui/material_ui.dart';

/// Palet warna resmi WASANA Mobile.
class WasanaColors {
  const WasanaColors._();

  static const Color primaryBlack = Color(0xFF100E0B);
  static const Color darkBrown = Color(0xFF30251C);
  static const Color champagneGold = Color(0xFFB69A70);
  static const Color ivoryBackground = Color(0xFFF4EFE5);
  static const Color warmSurface = Color(0xFFFAF8F3);
  static const Color whiteSurface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF171411);
  static const Color textSecondary = Color(0xFF766F66);
  static const Color borderSubtle = Color(0xFFE5DDD0);
}

/// Konfigurasi Material 3 theme untuk seluruh aplikasi WASANA Mobile.
class WasanaTheme {
  const WasanaTheme._();

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: WasanaColors.primaryBlack,
      onPrimary: WasanaColors.whiteSurface,
      secondary: WasanaColors.darkBrown,
      onSecondary: WasanaColors.whiteSurface,
      tertiary: WasanaColors.champagneGold,
      onTertiary: WasanaColors.primaryBlack,
      error: Color(0xFFB3261E),
      onError: WasanaColors.whiteSurface,
      surface: WasanaColors.warmSurface,
      onSurface: WasanaColors.textPrimary,
      onSurfaceVariant: WasanaColors.textSecondary,
      outline: WasanaColors.borderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: WasanaColors.ivoryBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: WasanaColors.ivoryBackground,
        foregroundColor: WasanaColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: WasanaColors.whiteSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: WasanaColors.borderSubtle),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: WasanaColors.primaryBlack,
          foregroundColor: WasanaColors.whiteSurface,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
