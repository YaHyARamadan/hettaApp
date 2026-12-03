import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_order_details.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/order_status_style.dart';
import 'package:material_ui/material_ui.dart';

/// An order for the admin, with a menu to move it to another status.
class AdminOrderCard extends StatelessWidget {
  const AdminOrderCard({
    super.key,
    required this.order,
    required this.onStatus,
  });

  final StaffOrder order;
  final ValueChanged<OrderStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      borderRadius: 16,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: StaffOrderDetails(order: order)),
          PopupMenuButton<OrderStatus>(
            tooltip: l10n.adminChangeStatus,
            icon: const Icon(AppIcons.edit),
            onSelected: onStatus,
            itemBuilder: (context) => [
              for (final OrderStatus status in OrderStatus.values)
                if (status != order.status)
                  PopupMenuItem(
                    value: status,
                    child: Row(
                      children: [
                        Icon(status.icon, color: status.color, size: 18),
                        const SizedBox(width: 8),
                        Text(status.label(l10n)),
                      ],
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
