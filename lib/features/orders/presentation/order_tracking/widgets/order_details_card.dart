import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/order_item_thumb.dart';
import 'package:material_ui/material_ui.dart';

/// The order number and a row of item thumbnails, with a "+N" tile when there
/// are more items than fit.
class OrderDetailsCard extends StatelessWidget {
  const OrderDetailsCard({
    super.key,
    required this.orderId,
    required this.items,
  });

  static const int _maxVisible = 3;

  final String orderId;
  final List<OrderItem> items;

  @override
  Widget build(BuildContext context) {
    final int hidden = items.length - _maxVisible;
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).trackingOrderDetails,
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Text(
                '#$orderId',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.6),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final OrderItem item in items.take(_maxVisible)) ...[
                Expanded(child: OrderItemThumb.image(item: item)),
                const SizedBox(width: 8),
              ],
              if (hidden > 0)
                Expanded(child: OrderItemThumb.more(count: hidden))
              else
                const Spacer(),
            ],
          ),
        ],
      ),
    );
  }
}
