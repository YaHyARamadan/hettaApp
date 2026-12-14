import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// The dashboard when nothing happened in the period: why it is empty and
/// what fills it.
class RiderQuietPeriod extends StatelessWidget {
  const RiderQuietPeriod({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.riderTile,
              shape: BoxShape.circle,
            ),
            child: const Icon(AppIcons.trending, color: AppColors.onPrimary),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.walletQuietTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.walletQuietBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink700),
          ),
        ],
      ),
    );
  }
}
