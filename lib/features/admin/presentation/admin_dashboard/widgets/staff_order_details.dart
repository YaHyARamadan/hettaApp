import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/widgets/order_status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// The facts about an order a staff member needs: number, time, status,
/// customer, drop-off address, items and the cash to collect.
class StaffOrderDetails extends StatelessWidget {
  const StaffOrderDetails({super.key, required this.order});

  final StaffOrder order;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final TextStyle muted = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.orderDetailsOrderNumber(order.id),
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            OrderStatusChip(status: order.status),
          ],
        ),
        Text(Formatters.formatDateTime(order.createdAt), style: muted),
        const SizedBox(height: 8),
        if (order.customerName.isNotEmpty)
          Row(
            children: [
              const Icon(AppIcons.person, size: 16),
              const SizedBox(width: 6),
              Expanded(child: Text(order.customerName)),
            ],
          ),
        if (order.addressText.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(AppIcons.location, size: 16),
              const SizedBox(width: 6),
              Expanded(child: Text(order.addressText)),
            ],
          ),
        if (order.hasPickup)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(AppIcons.storefront, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.staffBuyFrom(
                    order.pickupLabel.isEmpty ? '—' : order.pickupLabel,
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(l10n.staffItems(order.itemCount), style: muted),
            const Spacer(),
            Text(
              Formatters.formatPiasters(order.totalInPiasters, lang),
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        Text(switch (order.paymentMethod) {
          'card' => l10n.staffCard,
          'instapay' || 'vodafone_cash' => l10n.staffTransfer,
          _ => l10n.staffCash,
        }, style: muted),
        if (order.extraFeeInPiasters > 0)
          Text(
            l10n.staffExtraFee(
              Formatters.formatPiasters(order.extraFeeInPiasters, lang),
              order.extraFeeStatus.name,
            ),
            style: muted,
          ),
        if (order.riderName.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                const Icon(AppIcons.delivery, size: 16),
                const SizedBox(width: 6),
                Text(order.riderName, style: muted),
              ],
            ),
          ),
      ],
    );
  }
}
