import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/stats_value_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The period's totals: volume, then money for each side.
class StatsSummaryGrid extends StatelessWidget {
  const StatsSummaryGrid({super.key, required this.stats});

  final DeliveryStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(num v) => Formatters.formatPiasters(v.round(), lang);
    String count(num v) => '${v.round()}';
    String km(num v) => l10n.checkoutDistance(v.toStringAsFixed(1));
    final List<StatsValueTile> tiles = [
      StatsValueTile(
        icon: AppIcons.cash,
        label: l10n.adminStatsCompanyMargin,
        value: stats.companyMargin,
        format: money,
        highlight: true,
      ),
      StatsValueTile(
        icon: AppIcons.delivery,
        label: l10n.adminStatsRiderEarnings,
        value: stats.riderEarnings,
        format: money,
      ),
      StatsValueTile(
        icon: AppIcons.wallet,
        label: l10n.adminStatsAppFees,
        value: stats.appFees,
        format: money,
      ),
      StatsValueTile(
        icon: AppIcons.receipt,
        label: l10n.adminStatsDelivery,
        value: stats.delivery,
        format: money,
      ),
      StatsValueTile(
        icon: AppIcons.bag,
        label: l10n.adminStatsGoods,
        value: stats.goods,
        format: money,
      ),
      StatsValueTile(
        icon: AppIcons.offer,
        label: l10n.adminStatsDiscounts,
        value: stats.discounts,
        format: money,
      ),
      StatsValueTile(
        icon: AppIcons.orders,
        label: l10n.adminStatsOrders,
        value: stats.orders,
        format: count,
      ),
      StatsValueTile(
        icon: AppIcons.cart,
        label: l10n.adminStatsItems,
        value: stats.items,
        format: count,
      ),
      StatsValueTile(
        icon: AppIcons.location,
        label: l10n.adminStatsKm,
        value: stats.km,
        format: km,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns = constraints.maxWidth >= 520 ? 3 : 2;
        const double gap = 8;
        final double width =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles) SizedBox(width: width, child: tile),
          ],
        );
      },
    );
  }
}
