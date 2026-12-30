import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radii.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Material 3 Theme eksklusif untuk Admin WASANA (surface gelap & aksen champagne gold).
class AdminTheme {
  const AdminTheme._();

  static ThemeData get theme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: WasanaColors.champagneGold,
      onPrimary: WasanaColors.primaryBlack,
      secondary: WasanaColors.darkBrown,
      onSecondary: WasanaColors.adminTextPrimary,
      tertiary: WasanaColors.champagneGoldLight,
      onTertiary: WasanaColors.primaryBlack,
      error: Color(0xFFE67C73),
      onError: WasanaColors.primaryBlack,
      surface: WasanaColors.adminSurface,
      onSurface: WasanaColors.adminTextPrimary,
      surfaceContainerLowest: WasanaColors.adminBackground,
      surfaceContainerLow: WasanaColors.adminSurface,
      surfaceContainer: WasanaColors.adminSurfaceElevated,
      surfaceContainerHigh: WasanaColors.darkBrown,
      onSurfaceVariant: WasanaColors.adminTextSecondary,
      outline: WasanaColors.adminBorder,
      outlineVariant: WasanaColors.adminBorder,
    );

    final textTheme = WasanaTypography.buildTextTheme(
      primaryInk: WasanaColors.adminTextPrimary,
      secondaryInk: WasanaColors.adminTextSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: WasanaColors.adminBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: WasanaColors.adminBackground,
        foregroundColor: WasanaColors.adminTextPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: WasanaColors.adminSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: WasanaRadii.cardRadius,
          side: const BorderSide(color: WasanaColors.adminBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: WasanaColors.adminBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WasanaColors.adminSurfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WasanaSpacing.md,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: WasanaColors.adminTextSecondary,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: WasanaColors.champagneGoldLight,
        ),
        border: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(color: WasanaColors.adminBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(color: WasanaColors.adminBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(
            color: WasanaColors.champagneGold,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(color: Color(0xFFE67C73)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(color: Color(0xFFE67C73), width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: WasanaColors.champagneGold,
          foregroundColor: WasanaColors.primaryBlack,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: WasanaSpacing.lg,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(borderRadius: WasanaRadii.buttonRadius),
          textStyle: textTheme.labelLarge?.copyWith(
            color: WasanaColors.primaryBlack,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: WasanaColors.champagneGoldLight,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: WasanaSpacing.lg,
            vertical: 12,
          ),
          side: const BorderSide(color: WasanaColors.champagneGold, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: WasanaRadii.buttonRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: WasanaColors.adminSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: WasanaColors.darkBrown,
        height: 70,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? WasanaColors.champagneGold
                : WasanaColors.adminTextSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? WasanaColors.champagneGold
                : WasanaColors.adminTextSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: WasanaColors.adminSurface,
        indicatorColor: WasanaColors.darkBrown,
        selectedIconTheme: const IconThemeData(
          color: WasanaColors.champagneGold,
        ),
        unselectedIconTheme: const IconThemeData(
          color: WasanaColors.adminTextSecondary,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: WasanaColors.champagneGold,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: WasanaColors.adminTextSecondary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: WasanaColors.adminSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: WasanaRadii.cardRadius),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: WasanaColors.darkBrown,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: WasanaColors.adminTextPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: WasanaRadii.buttonRadius),
      ),
    );
  }
}
