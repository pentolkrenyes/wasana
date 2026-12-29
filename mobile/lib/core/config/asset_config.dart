/// Konfigurasi terpusat asset visual WASANA Mobile.
///
/// Saat logo dan materi foto resmi WASANA tersedia pada `assets/images/`
/// atau `assets/icons/`, cukup daftarkan path di `pubspec.yaml` dan atur
/// konstanta di file ini tanpa mengubah kode layar satu per satu.
class AssetConfig {
  const AssetConfig._();

  /// Path asset logo utama untuk background gelap (splash / admin).
  /// Bernilai `null` sampai asset logo resmi WASANA disediakan.
  static const String? logoLightOnDarkAssetPath = null;

  /// Path asset logo utama untuk background terang (customer / header).
  /// Bernilai `null` sampai asset logo resmi WASANA disediakan.
  static const String? logoDarkOnLightAssetPath = null;

  /// Direktori standar penempatan asset lokal.
  static const String imagesDirectory = 'assets/images';
  static const String iconsDirectory = 'assets/icons';
  static const String fontsDirectory = 'assets/fonts';
}
