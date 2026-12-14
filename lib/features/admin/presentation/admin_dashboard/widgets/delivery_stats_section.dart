import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/delivery_stats_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/rider_stats_row.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/stats_period_chips.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/stats_summary_grid.dart';
import 'package:material_ui/material_ui.dart';

/// Profits and volume for a period, then each rider's part.
class DeliveryStatsSection extends StatelessWidget {
  const DeliveryStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DeliveryStatsCubit cubit = context.read<DeliveryStatsCubit>();
    return BlocBuilder<DeliveryStatsCubit, LoadState<DeliveryStats>>(
      builder: (context, state) => AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionHeader(title: l10n.adminStatsTitle),
            StatsPeriodChips(
              selected: cubit.period,
              onSelected: cubit.setPeriod,
            ),
            const SizedBox(height: 12),
            AppLoadStateView<DeliveryStats>(
              state: state,
              onRetry: cubit.load,
              loading: const SkeletonBox(height: 220),
              isEmpty: (stats) => stats.riders.isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.orders,
                message: l10n.adminStatsEmpty,
              ),
              builder: (stats) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StatsSummaryGrid(stats: stats),
                  const SizedBox(height: 8),
                  for (final row in stats.riders) RiderStatsRow(row: row),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
