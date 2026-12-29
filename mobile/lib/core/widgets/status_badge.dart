import 'package:material_ui/material_ui.dart';

import '../../shared/models/booking_status.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';

/// Lencana status booking konsisten untuk seluruh 7 status WASANA.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.status,
    super.key,
    this.customLabel,
    this.compact = false,
  });

  final BookingStatus status;
  final String? customLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _resolvePalette(status: status, isDark: isDark);
    final label = (customLabel != null && customLabel!.trim().isNotEmpty)
        ? customLabel!.trim()
        : status.label;

    return Semantics(
      label: 'Status booking: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? WasanaSpacing.xs : WasanaSpacing.sm,
          vertical: compact ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: WasanaRadii.badgeRadius,
          border: Border.all(color: palette.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: palette.dot,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: palette.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _StatusPalette _resolvePalette({
    required BookingStatus status,
    required bool isDark,
  }) {
    if (isDark) {
      switch (status) {
        case BookingStatus.pending:
          return _StatusPalette(
            background: const Color(0xFF2B2214),
            border: const Color(0xFF6B5028),
            foreground: const Color(0xFFF3CF8A),
            dot: const Color(0xFFF3CF8A),
          );
        case BookingStatus.contacted:
        case BookingStatus.negotiation:
          return _StatusPalette(
            background: const Color(0xFF1A2533),
            border: const Color(0xFF3E5673),
            foreground: const Color(0xFFA9C5EB),
            dot: const Color(0xFFA9C5EB),
          );
        case BookingStatus.waitingConfirmation:
          return _StatusPalette(
            background: const Color(0xFF2C2318),
            border: WasanaColors.champagneGold,
            foreground: WasanaColors.champagneGoldLight,
            dot: WasanaColors.champagneGold,
          );
        case BookingStatus.confirmed:
          return _StatusPalette(
            background: const Color(0xFF152C20),
            border: const Color(0xFF2E6F4E),
            foreground: const Color(0xFF8ED9B0),
            dot: const Color(0xFF56C288),
          );
        case BookingStatus.completed:
          return _StatusPalette(
            background: WasanaColors.adminSurfaceElevated,
            border: WasanaColors.adminBorder,
            foreground: WasanaColors.adminTextPrimary,
            dot: WasanaColors.champagneGold,
          );
        case BookingStatus.cancelled:
          return _StatusPalette(
            background: const Color(0xFF351918),
            border: const Color(0xFF7D3431),
            foreground: const Color(0xFFF29D96),
            dot: const Color(0xFFF29D96),
          );
      }
    }

    switch (status) {
      case BookingStatus.pending:
        return const _StatusPalette(
          background: WasanaColors.warningSoft,
          border: Color(0xFFE1C38B),
          foreground: WasanaColors.warning,
          dot: WasanaColors.warning,
        );
      case BookingStatus.contacted:
      case BookingStatus.negotiation:
        return const _StatusPalette(
          background: WasanaColors.infoSoft,
          border: Color(0xFFBFD0E5),
          foreground: WasanaColors.info,
          dot: WasanaColors.info,
        );
      case BookingStatus.waitingConfirmation:
        return const _StatusPalette(
          background: WasanaColors.champagneGoldSoft,
          border: WasanaColors.champagneGold,
          foreground: WasanaColors.darkBrown,
          dot: WasanaColors.champagneGold,
        );
      case BookingStatus.confirmed:
        return const _StatusPalette(
          background: WasanaColors.successSoft,
          border: Color(0xFFA7D3BA),
          foreground: WasanaColors.success,
          dot: WasanaColors.success,
        );
      case BookingStatus.completed:
        return const _StatusPalette(
          background: WasanaColors.neutralSoft,
          border: WasanaColors.borderSubtle,
          foreground: WasanaColors.darkBrown,
          dot: WasanaColors.darkBrown,
        );
      case BookingStatus.cancelled:
        return const _StatusPalette(
          background: WasanaColors.errorSoft,
          border: Color(0xFFE7B6B2),
          foreground: WasanaColors.error,
          dot: WasanaColors.error,
        );
    }
  }
}

class _StatusPalette {
  const _StatusPalette({
    required this.background,
    required this.border,
    required this.foreground,
    required this.dot,
  });

  final Color background;
  final Color border;
  final Color foreground;
  final Color dot;
}
