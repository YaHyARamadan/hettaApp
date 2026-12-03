import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/admin.dart';
import 'package:hetta/features/rider/presentation/rider_home/widgets/rider_order_actions.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// An order for the rider, with the next step under it.
class RiderOrderCard extends StatelessWidget {
  const RiderOrderCard({super.key, required this.order});

  final StaffOrder order;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    borderRadius: 16,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StaffOrderDetails(order: order),
        const SizedBox(height: 12),
        RiderOrderActions(order: order),
      ],
    ),
  );
}
