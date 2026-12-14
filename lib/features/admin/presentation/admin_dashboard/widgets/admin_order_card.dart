import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/order_status_menu.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_order_details.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// An order for the admin, with a menu to move it to another status; tap
/// it for the whole order.
class AdminOrderCard extends StatelessWidget {
  const AdminOrderCard({
    super.key,
    required this.order,
    required this.onStatus,
    this.onTap,
  });

  final StaffOrder order;
  final ValueChanged<OrderStatus> onStatus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    borderRadius: 16,
    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: StaffOrderDetails(order: order)),
        OrderStatusMenu(current: order.status, onSelected: onStatus),
      ],
    ),
  );
}
