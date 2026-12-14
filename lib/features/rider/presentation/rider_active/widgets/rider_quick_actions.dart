import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_active_order_builder.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_purchase_button.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_rate_customer.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_next_step_button.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_waiting_banner.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// The step button inside the chat, above the input bar: the next step of
/// the delivery (for a private order at the shop, its bill first), a wait
/// while the customer answers a price, and after delivery the customer's
/// rating.
class RiderQuickActions extends StatelessWidget {
  const RiderQuickActions({super.key, required this.orderId});

  final String orderId;

  static Widget? _actionFor(StaffOrder order) {
    if (order.status == OrderStatus.delivered) {
      return RiderRateCustomer(order: order);
    }
    if (!order.status.isActive) return null;
    if (order.awaitingFeeAnswer) return RiderWaitingBanner(order: order);
    if (order.riderStep.next == null) return null;
    // A private order leaves the shop only with its bill and receipt.
    if (order.needsPurchase && order.riderStep.next == RiderStep.pickedUp) {
      return RiderPurchaseButton(order: order);
    }
    return RiderNextStepButton(order: order);
  }

  @override
  Widget build(BuildContext context) => RiderActiveOrderBuilder(
    orderId: orderId,
    builder: (context, order) {
      final Widget? action = _actionFor(order);
      if (action == null) return const SizedBox.shrink();
      return DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: action,
        ),
      );
    },
  );
}
