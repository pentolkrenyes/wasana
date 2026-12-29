import 'package:material_ui/material_ui.dart';

import '../config/asset_config.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Variasi tampilan logo / wordmark WASANA sesuai latar belakang.
enum WasanaWordmarkTone { lightOnDark, darkOnLight }

/// Logo / wordmark resmi WASANA.
///
/// Secara otomatis menampilkan asset gambar jika telah dikonfigurasi di
/// [AssetConfig], atau menggunakan wordmark tipografi serif sebagai placeholder
/// sementara tanpa menyertakan asset non-resmi.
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
    final assetPath = tone == WasanaWordmarkTone.lightOnDark
        ? AssetConfig.logoLightOnDarkAssetPath
        : AssetConfig.logoDarkOnLightAssetPath;

    final primaryInk = tone == WasanaWordmarkTone.lightOnDark
        ? WasanaColors.ivoryBackground
        : WasanaColors.primaryBlack;
    final secondaryInk = tone == WasanaWordmarkTone.lightOnDark
        ? WasanaColors.champagneGoldLight
        : WasanaColors.textSecondary;

    if (assetPath != null) {
      return Image.asset(
        assetPath,
        height: titleFontSize * 2,
        fit: BoxFit.contain,
        semanticLabel: AppConstants.fullBusinessName,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showMonogram) ...<Widget>[
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: tone == WasanaWordmarkTone.lightOnDark
                  ? WasanaColors.darkBrown
                  : WasanaColors.primaryBlack,
              borderRadius: BorderRadius.circular(WasanaRadii.lg),
              border: Border.all(color: WasanaColors.champagneGold, width: 1.4),
            ),
            alignment: Alignment.center,
            child: Text(
              'W',
              style: TextStyle(
                fontFamily: WasanaTypography.displayFontFamily,
                fontFamilyFallback: WasanaTypography.displayFontFallback,
                color: WasanaColors.champagneGold,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: WasanaSpacing.md),
        ],
        Text(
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
        if (showSubtitle) ...<Widget>[
          const SizedBox(height: WasanaSpacing.xxs),
          Text(
            'WEDDING ORGANIZER',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: WasanaColors.champagneGold,
              letterSpacing: 2.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (showTagline) ...<Widget>[
          const SizedBox(height: WasanaSpacing.sm),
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
