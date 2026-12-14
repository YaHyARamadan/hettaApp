import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_summary_row.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_file_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_icon_line.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// The bill and how it is paid, with what the rider is paid from.
class OrderMoneySection extends StatelessWidget {
  const OrderMoneySection({super.key, required this.file});

  final OrderFile file;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String egp(int piasters) => Formatters.formatPiasters(piasters, lang);
    final int? riderFee = file.riderFeeInPiasters;
    return OrderFileSection(
      icon: AppIcons.wallet,
      title: l10n.adminOrderMoney,
      child: Column(
        children: [
          OrderIconLine(
            icon: PaymentMethodText.icon(file.paymentMethod),
            text: [
              PaymentMethodText.name(l10n, file.paymentMethod),
              if (file.paymentReference.isNotEmpty)
                l10n.chatPaymentRef(file.paymentReference),
            ].join(' · '),
          ),
          AppSummaryRow(
            label: l10n.adminOrderSubtotal,
            value: egp(file.subtotalInPiasters),
          ),
          AppSummaryRow(
            label: l10n.adminOrderDelivery,
            value: egp(file.deliveryFeeInPiasters),
          ),
          if (file.discountInPiasters > 0)
            AppSummaryRow(
              label: l10n.adminOrderDiscount,
              value: '− ${egp(file.discountInPiasters)}',
            ),
          if (file.creditInPiasters > 0)
            AppSummaryRow(
              label: l10n.adminOrderCredit,
              value: '− ${egp(file.creditInPiasters)}',
            ),
          if (file.extraFeeStatus == ExtraFeeStatus.accepted &&
              file.extraFeeInPiasters > 0)
            AppSummaryRow(
              label: l10n.adminOrderExtraFee,
              value: egp(file.extraFeeInPiasters),
            ),
          AppSummaryRow(
            label: l10n.adminOrderTotal,
            value: egp(file.totalInPiasters),
            emphasized: true,
          ),
          if (riderFee != null)
            OrderIconLine(
              icon: AppIcons.delivery,
              text: l10n.adminOrderRiderFee(egp(riderFee)),
              muted: true,
            ),
        ],
      ),
    );
  }
}
