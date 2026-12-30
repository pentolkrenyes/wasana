/// Konfigurasi terpusat aset visual resmi WASANA Mobile.
class AssetConfig {
  const AssetConfig._();

  /// Aset master resmi logo WASANA berlatar cream rounded-square (1024x1024 RGBA WebP).
  static const String roundedIconAssetPath =
      'assets/branding/wasana_icon_rounded.webp';

  /// Aset foreground logo resmi WASANA transparan (monogram W, bintang gold,
  /// lengkungan gold, dan tulisan WASANA) untuk latar `#F9F4EA`.
  static const String foregroundLogoAssetPath =
      'assets/branding/wasana_logo_foreground.png';

  /// Aset untuk latar gelap maupun kartu gelap menggunakan rounded icon resmi.
  static const String logoLightOnDarkAssetPath = roundedIconAssetPath;

  /// Aset untuk latar terang / `#F9F4EA`.
  static const String logoDarkOnLightAssetPath = roundedIconAssetPath;

  /// Direktori standar penempatan asset lokal.
  static const String brandingDirectory = 'assets/branding';
  static const String imagesDirectory = 'assets/images';
  static const String iconsDirectory = 'assets/icons';
  static const String fontsDirectory = 'assets/fonts';
}
