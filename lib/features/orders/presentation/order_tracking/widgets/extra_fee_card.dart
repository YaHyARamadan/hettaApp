import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// The rider asked for an extra fee: accept it, or decline and another rider
/// takes the order.
class ExtraFeeCard extends StatelessWidget {
  const ExtraFeeCard({
    super.key,
    required this.feeInPiasters,
    required this.onAnswer,
  });

  final int feeInPiasters;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String fee = Formatters.formatPiasters(
      feeInPiasters,
      Localizations.localeOf(context).languageCode,
    );
    return AppSurfaceCard(
      color: AppColors.primarySoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.trackingExtraFeeTitle(fee),
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(l10n.trackingExtraFeeBody, style: AppTextStyles.caption),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onAnswer(false),
                  child: Text(l10n.trackingExtraFeeDecline),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.onSurface,
                    foregroundColor: AppColors.onSecondary,
                  ),
                  onPressed: () => onAnswer(true),
                  child: Text(l10n.trackingExtraFeeAccept),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
