import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/rider/domain/entities/rider_stats.dart';
import 'package:hetta/features/rider/presentation/rider_stats/cubit/rider_stats_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_stats/widgets/rider_stats_view.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's ratings and deliveries, read from the database, for their
/// account page.
class RiderStatsCard extends StatelessWidget {
  const RiderStatsCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<RiderStatsCubit>(
    create: (_) => getIt<RiderStatsCubit>()..load(),
    child: BlocBuilder<RiderStatsCubit, LoadState<RiderStats>>(
      builder: (context, state) => AppLoadStateView<RiderStats>(
        state: state,
        loading: const SkeletonBox(
          height: 180,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        onRetry: context.read<RiderStatsCubit>().load,
        builder: (stats) => RiderStatsView(stats: stats),
      ),
    ),
  );
}
