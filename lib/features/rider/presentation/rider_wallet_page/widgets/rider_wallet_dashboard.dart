import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/cubit/rider_wallet_stats_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_dashboard_content.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_dashboard_skeleton.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_period_selector.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_quiet_period.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_section_title.dart';
import 'package:material_ui/material_ui.dart';

/// The wallet's dashboard: the period picker, then the period's numbers
/// with all four states (loading, error with retry, quiet, loaded).
class RiderWalletDashboard extends StatelessWidget {
  const RiderWalletDashboard({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<RiderWalletStatsCubit, LoadState<RiderWalletStats>>(
    builder: (context, state) {
      final RiderWalletStatsCubit cubit = context.read<RiderWalletStatsCubit>();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RiderSectionTitle(
            title: AppLocalizations.of(context).walletDashboardTitle,
          ),
          RiderPeriodSelector(selected: cubit.period, onChanged: cubit.choose),
          const SizedBox(height: 12),
          AppLoadStateView<RiderWalletStats>(
            state: state,
            loading: const RiderDashboardSkeleton(),
            onRetry: cubit.load,
            isEmpty: (stats) => stats.isQuiet,
            empty: const RiderQuietPeriod(),
            builder: (stats) => RiderDashboardContent(stats: stats),
          ),
        ],
      );
    },
  );
}
