import 'package:hetta/shared/presentation/price_reason_text.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:material_ui/material_ui.dart';

/// The rider asks for a new total: the new and old prices, the rider's
/// reason, and the answer buttons. The order waits for the answer.
class PriceChangeCard extends StatelessWidget {
  const PriceChangeCard({
    super.key,
    required this.price,
    required this.onAnswer,
  });

  final PriceChange price;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return AppSurfaceCard(
      color: AppColors.primarySoft,
      selected: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(AppIcons.trending, color: AppColors.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.trackingPriceTitle(
                    Formatters.formatPiasters(price.newTotalInPiasters, lang),
                  ),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.trackingPriceBody(
              Formatters.formatPiasters(price.oldTotalInPiasters, lang),
            ),
            style: AppTextStyles.caption,
          ),
          if (price.reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '“${priceReasonText(AppLocalizations.of(context), price.reason)}”',
                style: AppTextStyles.body,
              ),
            ),
          ],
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
                    backgroundColor: AppColors.action,
                    foregroundColor: AppColors.onAction,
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
