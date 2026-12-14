import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/presentation/widgets/order_status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// An order to prepare; new ones can be accepted or rejected.
class StoreOrderCard extends StatelessWidget {
  const StoreOrderCard({
    super.key,
    required this.order,
    required this.onAnswer,
  });

  final StoreOrder order;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.orderDetailsOrderNumber(order.id),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                OrderStatusChip(status: order.status),
              ],
            ),
            Text(
              '${order.customerName} · ${Formatters.formatDateTime(order.createdAt)}',
            ),
            const SizedBox(height: 6),
            Text(order.items),
            const SizedBox(height: 6),
            Text(
              Formatters.formatPiasters(order.totalInPiasters, lang),
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            if (order.riderName.isNotEmpty) Text('🛵 ${order.riderName}'),
            if (order.status == OrderStatus.pending) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onAnswer(false),
                      child: Text(l10n.riderReject),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => onAnswer(true),
                      child: Text(l10n.storeAccept),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
