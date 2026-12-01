import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

/// The status of an order in the list, with its icon and color.
enum _OrderStatus {
  delivered(Icons.check_rounded, Color(0xFF27AE60)),
  onTheWay(Icons.delivery_dining_rounded, Color(0xFFF2B900)),
  pending(Icons.access_time_rounded, Color(0xFF777777)),
  cancelled(Icons.close_rounded, Color(0xFFE74C3C));

  const _OrderStatus(this.icon, this.color);

  final IconData icon;
  final Color color;

  String label(AppLocalizations l10n) => switch (this) {
    _OrderStatus.delivered => l10n.orderStatusDelivered,
    _OrderStatus.onTheWay => l10n.orderStatusOnTheWay,
    _OrderStatus.pending => l10n.orderStatusPending,
    _OrderStatus.cancelled => l10n.orderStatusCancelled,
  };
}

class OrdersPlaceholderScreen extends StatelessWidget {
  const OrdersPlaceholderScreen({super.key});

  // Mock order data until the orders list has a data source.
  static const List<(String, String, String, _OrderStatus)> _orders = [
    ('#12345', 'Today · 02:30 PM', 'EGP 165.00', _OrderStatus.delivered),
    ('#12344', 'Yesterday · 08:15 PM', 'EGP 242.50', _OrderStatus.onTheWay),
    ('#12343', 'Nov 2 · 06:20 PM', 'EGP 98.00', _OrderStatus.pending),
    ('#12342', 'Oct 30 · 07:10 PM', 'EGP 120.00', _OrderStatus.cancelled),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const HettaLogo(
                    width: 62,
                    height: 48,
                    excludeFromSemantics: true,
                  ),
                  const Spacer(),
                  const Icon(Icons.delete_outline_rounded, size: 25),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.ordersTitle,
                style: AppTextStyles.display.copyWith(fontSize: 27),
              ),
              Text(
                l10n.ordersSubtitle,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              const _OrderFilters(),
              const SizedBox(height: 14),
              for (final (
                    String id,
                    String date,
                    String amount,
                    _OrderStatus status,
                  )
                  in _orders)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _OrderCard(
                    id: id,
                    date: date,
                    amount: amount,
                    status: status,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderFilters extends StatelessWidget {
  const _OrderFilters();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: [
        _OrderFilter(label: l10n.commonAll, selected: true),
        _OrderFilter(label: l10n.orderStatusPending),
        _OrderFilter(label: l10n.orderStatusOnTheWay),
        _OrderFilter(label: l10n.orderStatusDelivered),
      ],
    );
  }
}

class _OrderFilter extends StatelessWidget {
  const _OrderFilter({required this.label, this.selected = false});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsetsDirectional.only(end: 5),
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: selected ? AppColors.onPrimary : AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: AppTextStyles.caption.copyWith(
          color: selected ? AppColors.onSecondary : AppColors.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
  });
  final String id;
  final String date;
  final String amount;
  final _OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color color = status.color;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.fastfood_rounded,
              size: 34,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(id, style: AppTextStyles.title.copyWith(fontSize: 14)),
                Text(date, style: AppTextStyles.caption),
                const SizedBox(height: 7),
                Text(
                  amount,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(status.icon, size: 14, color: color),
                    const SizedBox(width: 3),
                    Text(
                      status.label(l10n),
                      style: AppTextStyles.caption.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              OutlinedButton(
                onPressed: () => context.pushNamed(
                  RouteNames.orderTracking,
                  pathParameters: {'orderId': id.replaceFirst('#', '')},
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: const BorderSide(color: AppColors.onPrimary),
                ),
                child: Text(l10n.trackingOrderDetails),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
