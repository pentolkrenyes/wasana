import 'package:material_ui/material_ui.dart';

import '../config/asset_config.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Variasi tampilan logo / wordmark WASANA sesuai latar belakang.
enum WasanaWordmarkTone { lightOnDark, darkOnLight }

/// Logo dan wordmark resmi WASANA berbasis aset resmi pemilik proyek.
class WasanaWordmark extends StatelessWidget {
  const WasanaWordmark({
    super.key,
    this.tone = WasanaWordmarkTone.darkOnLight,
    this.showMonogram = true,
    this.showSubtitle = true,
    this.showTagline = false,
    this.titleFontSize = 28,
  });

  final WasanaWordmarkTone tone;
  final bool showMonogram;
  final bool showSubtitle;
  final bool showTagline;
  final double titleFontSize;

  @override
  Widget build(BuildContext context) {
    final primaryInk = tone == WasanaWordmarkTone.lightOnDark
        ? WasanaColors.ivoryBackground
        : WasanaColors.brandDarkBrown;
    final secondaryInk = tone == WasanaWordmarkTone.lightOnDark
        ? WasanaColors.champagneGoldLight
        : WasanaColors.textSecondary;

    if (!showMonogram) {
      return Text(
        AppConstants.appName,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: WasanaTypography.displayFontFamily,
          fontFamilyFallback: WasanaTypography.displayFontFallback,
          fontSize: titleFontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 4.5,
          color: primaryInk,
        ),
      );
    }

    final logoSize = (titleFontSize * 3.8).clamp(84.0, 140.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Image.asset(
          AssetConfig.roundedIconAssetPath,
          key: const Key('wasana-official-logo'),
          width: logoSize,
          height: logoSize,
          fit: BoxFit.contain,
          semanticLabel: AppConstants.appName,
          errorBuilder: (_, _, _) => Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: WasanaTypography.displayFontFamily,
              fontFamilyFallback: WasanaTypography.displayFontFallback,
              fontSize: titleFontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 4.5,
              color: primaryInk,
            ),
          ),
        ),
        if (showTagline) ...<Widget>[
          const SizedBox(height: WasanaSpacing.md),
          Text(
            AppConstants.tagline,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: secondaryInk, height: 1.45),
          ),
        ],
      ],
    );
  }
}
