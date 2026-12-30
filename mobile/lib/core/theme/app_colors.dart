import 'package:material_ui/material_ui.dart';

/// Palet warna dan token semantik resmi WASANA Mobile.
///
/// Seluruh tampilan Customer maupun Admin harus merujuk token di kelas ini
/// agar konsisten dan bebas hardcode warna di level screen.
class WasanaColors {
  const WasanaColors._();

  // Brand Core Palette
  static const Color primaryBlack = Color(0xFF100E0B);
  static const Color darkBrown = Color(0xFF30251C);
  static const Color champagneGold = Color(0xFFB69A70);
  static const Color champagneGoldLight = Color(0xFFD2BE9C);
  static const Color champagneGoldSoft = Color(0xFFF3ECE0);

  // Official Brand Logo Palette (Ikon & Splash Resmi)
  static const Color brandCream = Color(0xFFF9F4EA);
  static const Color brandDarkBrown = Color(0xFF4B2E1E);
  static const Color brandGold = Color(0xFFC9A45C);

  // Customer Light Surfaces & Ink
  static const Color ivoryBackground = Color(0xFFF4EFE5);
  static const Color warmSurface = Color(0xFFFAF8F3);
  static const Color whiteSurface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF171411);
  static const Color textSecondary = Color(0xFF766F66);
  static const Color borderSubtle = Color(0xFFE5DDD0);

  // Admin Executive Dark Surfaces & Ink
  static const Color adminBackground = Color(0xFF100E0B);
  static const Color adminSurface = Color(0xFF1B1612);
  static const Color adminSurfaceElevated = Color(0xFF261E17);
  static const Color adminBorder = Color(0xFF3D3126);
  static const Color adminTextPrimary = Color(0xFFF4EFE5);
  static const Color adminTextSecondary = Color(0xFFC7BEB2);

  // Semantic Status Colors (elegan & hangat, selaras dengan tema pernikahan)
  static const Color success = Color(0xFF2E6F4E);
  static const Color successSoft = Color(0xFFEAF3EE);
  static const Color warning = Color(0xFF9A6B21);
  static const Color warningSoft = Color(0xFFF9F1E2);
  static const Color error = Color(0xFFB3261E);
  static const Color errorSoft = Color(0xFFFAECEA);
  static const Color info = Color(0xFF4C5F7A);
  static const Color infoSoft = Color(0xFFEDF1F7);
  static const Color neutralSoft = Color(0xFFECE6DC);
}
