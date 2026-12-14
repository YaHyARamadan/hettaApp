import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_earnings_chart.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_earnings_summary.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_money_flow.dart';
import 'package:material_ui/material_ui.dart';

/// The dashboard for a period with money in it: the headline, the chart
/// and where the money went.
class RiderDashboardContent extends StatelessWidget {
  const RiderDashboardContent({super.key, required this.stats});

  final RiderWalletStats stats;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      RiderEarningsSummary(stats: stats),
      RiderEarningsChart(stats: stats),
      RiderMoneyFlow(stats: stats),
    ],
  );
}
