import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:material_ui/material_ui.dart';

/// Above the button: what delivery costs, and that the items are paid at
/// the receipt's price once the rider buys them.
class RequestDeliveryNote extends StatelessWidget {
  const RequestDeliveryNote({super.key, required this.feeInPiasters});

  /// Null while the delivery is not priced yet.
  final int? feeInPiasters;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          if (feeInPiasters case final int fee)
            Text(
              l10n.requestDeliveryFee(
                fee == 0
                    ? l10n.commonFree
                    : Formatters.formatPiasters(fee, language),
              ),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          Text(
            l10n.requestItemsLater,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
          ),
        ],
      ),
    );
  }
}
