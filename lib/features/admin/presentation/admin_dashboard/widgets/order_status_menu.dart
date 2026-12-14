import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/presentation/order_status_style.dart';
import 'package:material_ui/material_ui.dart';

/// The admin's menu that moves an order to another status.
class OrderStatusMenu extends StatelessWidget {
  const OrderStatusMenu({
    super.key,
    required this.current,
    required this.onSelected,
    this.color,
  });

  final OrderStatus current;
  final ValueChanged<OrderStatus> onSelected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopupMenuButton<OrderStatus>(
      tooltip: l10n.adminChangeStatus,
      icon: Icon(AppIcons.edit, color: color),
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final OrderStatus status in OrderStatus.values)
          if (status != current)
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
    );
  }
}
