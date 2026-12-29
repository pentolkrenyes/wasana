import 'package:material_ui/material_ui.dart';

/// Konfigurasi tipografi WASANA Mobile:
/// - Heading: serif editorial elegan.
/// - Body & UI labels: sans-serif bersih & modern.
/// - Angka harga/statistik: tabular figures agar sejajar rapi.
class WasanaTypography {
  const WasanaTypography._();

  static const String displayFontFamily = 'serif';
  static const List<String> displayFontFallback = <String>[
    'Georgia',
    'Noto Serif',
    'Times New Roman',
    'serif',
  ];

  static const List<FontFeature> numericFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Membentuk [TextTheme] lengkap sesuai warna tinta tema aktif.
  static TextTheme buildTextTheme({
    required Color primaryInk,
    required Color secondaryInk,
  }) {
    final base = TextTheme(
      displaySmall: TextStyle(
        fontFamily: displayFontFamily,
        fontFamilyFallback: displayFontFallback,
        fontSize: 30,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: primaryInk,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontFamilyFallback: displayFontFallback,
        fontSize: 24,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.25,
        color: primaryInk,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFontFamily,
        fontFamilyFallback: displayFontFallback,
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: primaryInk,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontFamilyFallback: displayFontFallback,
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: primaryInk,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryInk,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primaryInk,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primaryInk,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: secondaryInk,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: primaryInk,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: secondaryInk,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: secondaryInk,
      ),
    );

    return base;
  }

  /// Style angka harga & statistik dengan tabular figures.
  static TextStyle priceStyle(
    BuildContext context, {
    double fontSize = 18,
    Color? color,
  }) {
    final theme = Theme.of(context);
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: color ?? theme.colorScheme.onSurface,
      fontFeatures: numericFeatures,
    );
  }
}
