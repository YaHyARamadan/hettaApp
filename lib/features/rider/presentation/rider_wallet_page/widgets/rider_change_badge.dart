import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:material_ui/material_ui.dart';

/// How the period's earnings compare with the period before: up in green,
/// down in red, on the dark summary card. Nothing when neither earned.
class RiderChangeBadge extends StatelessWidget {
  const RiderChangeBadge({super.key, required this.stats});

  final RiderWalletStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? change = stats.earningsChangePercent;
    if (change == null && stats.earningsInPiasters == 0) {
      return const SizedBox.shrink();
    }
    final (IconData icon, Color tint, String text) = switch (change) {
      null => (AppIcons.star, AppColors.primary, l10n.walletChangeFirst),
      0 => (
        AppIcons.trendingFlat,
        AppColors.onSecondary,
        l10n.walletChangeSame,
      ),
      > 0 => (
        AppIcons.trending,
        AppColors.success,
        l10n.walletChangeUp('$change'),
      ),
      _ => (
        AppIcons.trendingDown,
        AppColors.error,
        l10n.walletChangeDown('${change.abs()}'),
      ),
    };
    final Color tone = AppColors.readableOn(AppColors.riderInk, tint);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 12, 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: tone),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(
                color: tone,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
