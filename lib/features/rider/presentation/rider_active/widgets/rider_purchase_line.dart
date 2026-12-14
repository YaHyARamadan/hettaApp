import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_image_viewer.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Once a private order's bill is in: what the rider paid, what the
/// customer pays, and the receipt to open.
class RiderPurchaseLine extends StatelessWidget {
  const RiderPurchaseLine({
    super.key,
    required this.order,
    required this.purchaseInPiasters,
  });

  final StaffOrder order;
  final int purchaseInPiasters;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String? receipt = order.receiptUrl;
    return Row(
      children: [
        Icon(AppIcons.receipt, size: 20, color: AppColors.ink500),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.riderPurchaseDone(
              Formatters.formatPiasters(purchaseInPiasters, lang),
              Formatters.formatPiasters(order.totalInPiasters, lang),
            ),
            style: AppTextStyles.caption.copyWith(color: AppColors.ink700),
          ),
        ),
        if (receipt != null)
          TextButton(
            onPressed: () => AppImageViewer.show(context, images: [receipt]),
            child: Text(l10n.riderPurchaseReceipt),
          ),
      ],
    );
  }
}
