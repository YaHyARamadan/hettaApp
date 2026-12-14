import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_filter_pill.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_state.dart';
import 'package:material_ui/material_ui.dart';

/// The status filters: all, pending, on the way, delivered.
class OrderFilterBar extends StatelessWidget {
  const OrderFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final OrdersFilter selected;
  final ValueChanged<OrdersFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<OrdersFilter, String> labels = {
      OrdersFilter.all: l10n.commonAll,
      OrdersFilter.pending: l10n.orderStatusPending,
      OrdersFilter.onTheWay: l10n.orderStatusOnTheWay,
      OrdersFilter.delivered: l10n.orderStatusDelivered,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final MapEntry<OrdersFilter, String> entry in labels.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: AppFilterPill(
                label: entry.value,
                selected: entry.key == selected,
                onTap: () => onSelected(entry.key),
              ),
            ),
        ],
      ),
    );
  }
}
