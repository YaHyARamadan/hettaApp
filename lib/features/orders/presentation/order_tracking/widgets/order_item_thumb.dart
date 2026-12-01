import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:material_ui/material_ui.dart';

/// A square tile in the order details row: an item image, or the "+N" count
/// of items that don't fit.
class OrderItemThumb extends StatelessWidget {
  const OrderItemThumb.image({super.key, required OrderItem this.item})
    : count = null;

  const OrderItemThumb.more({super.key, required int this.count}) : item = null;

  final OrderItem? item;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final OrderItem? orderItem = item;
    return AspectRatio(
      aspectRatio: 1,
      child: orderItem != null
          ? Semantics(
              label: orderItem.name,
              image: true,
              child: AppNetworkImage(
                source: orderItem.imageUrl,
                fit: BoxFit.contain,
                borderRadius: BorderRadius.circular(16),
              ),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primarySoft.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  '+$count',
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ),
    );
  }
}
