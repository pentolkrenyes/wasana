import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radii.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Material 3 Light Theme untuk pengalaman Calon Pengantin (Customer) & Publik.
class CustomerTheme {
  const CustomerTheme._();

  static ThemeData get theme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: WasanaColors.primaryBlack,
      onPrimary: WasanaColors.whiteSurface,
      secondary: WasanaColors.darkBrown,
      onSecondary: WasanaColors.whiteSurface,
      tertiary: WasanaColors.champagneGold,
      onTertiary: WasanaColors.primaryBlack,
      error: WasanaColors.error,
      onError: WasanaColors.whiteSurface,
      surface: WasanaColors.warmSurface,
      onSurface: WasanaColors.textPrimary,
      surfaceContainerLowest: WasanaColors.whiteSurface,
      surfaceContainerLow: WasanaColors.warmSurface,
      surfaceContainer: WasanaColors.ivoryBackground,
      surfaceContainerHigh: Color(0xFFECE5D8),
      onSurfaceVariant: WasanaColors.textSecondary,
      outline: WasanaColors.borderSubtle,
      outlineVariant: WasanaColors.borderSubtle,
    );

    final textTheme = WasanaTypography.buildTextTheme(
      primaryInk: WasanaColors.textPrimary,
      secondaryInk: WasanaColors.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: WasanaColors.ivoryBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: WasanaColors.ivoryBackground,
        foregroundColor: WasanaColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: WasanaColors.whiteSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: WasanaRadii.cardRadius,
          side: const BorderSide(color: WasanaColors.borderSubtle),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: WasanaColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WasanaColors.whiteSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WasanaSpacing.md,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: WasanaColors.textSecondary,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: WasanaColors.darkBrown,
        ),
        border: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(color: WasanaColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(color: WasanaColors.borderSubtle),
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
          borderSide: const BorderSide(color: WasanaColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: WasanaRadii.inputRadius,
          borderSide: const BorderSide(color: WasanaColors.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: WasanaColors.primaryBlack,
          foregroundColor: WasanaColors.whiteSurface,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: WasanaSpacing.lg,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(borderRadius: WasanaRadii.buttonRadius),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: WasanaColors.darkBrown,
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
        backgroundColor: WasanaColors.whiteSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: WasanaColors.champagneGoldSoft,
        height: 70,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? WasanaColors.darkBrown
                : WasanaColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? WasanaColors.champagneGold
                : WasanaColors.textSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: WasanaColors.whiteSurface,
        indicatorColor: WasanaColors.champagneGoldSoft,
        selectedIconTheme: const IconThemeData(
          color: WasanaColors.champagneGold,
        ),
        unselectedIconTheme: const IconThemeData(
          color: WasanaColors.textSecondary,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: WasanaColors.darkBrown,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: WasanaColors.textSecondary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: WasanaColors.whiteSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: WasanaRadii.cardRadius),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: WasanaColors.primaryBlack,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: WasanaColors.whiteSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: WasanaRadii.buttonRadius),
      ),
    );
  }
}
