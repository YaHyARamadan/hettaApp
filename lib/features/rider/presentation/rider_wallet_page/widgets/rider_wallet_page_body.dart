import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_wallet_card.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/cubit/rider_wallet_stats_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_recent_transactions.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_wallet_dashboard.dart';
import 'package:material_ui/material_ui.dart';

/// The wallet page's scroll: the balance card, the dashboard and the
/// latest transactions. Pull to refresh reads the wallet and the period
/// again, keeping the numbers on screen meanwhile.
class RiderWalletPageBody extends StatelessWidget {
  const RiderWalletPageBody({super.key});

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () => Future.wait([
      context.read<RiderWalletCubit>().load(silent: true),
      context.read<RiderWalletStatsCubit>().load(silent: true),
    ]),
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: const [
        RiderWalletCard(),
        RiderWalletDashboard(),
        RiderRecentTransactions(),
      ],
    ),
  );
}
