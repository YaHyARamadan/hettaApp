import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/rider/domain/entities/rider_rating.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/cubit/rider_ratings_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/widgets/rider_rating_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The ratings the rider [received], or gave, newest first.
class RiderRatingsList extends StatelessWidget {
  const RiderRatingsList({super.key, required this.received});

  final bool received;

  List<RiderRating> _pick(List<RiderRating> all) => [
    for (final RiderRating r in all)
      if (r.received == received) r,
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<RiderRatingsCubit, LoadState<List<RiderRating>>>(
      builder: (context, state) => AppLoadStateView<List<RiderRating>>(
        state: state,
        onRetry: context.read<RiderRatingsCubit>().load,
        loading: const Padding(
          padding: EdgeInsets.all(16),
          child: SkeletonBox(
            height: 64,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
        isEmpty: (all) => _pick(all).isEmpty,
        empty: AppEmptyView(
          icon: AppIcons.starOutline,
          message: received
              ? l10n.riderRatingsNoneReceived
              : l10n.riderRatingsNoneGiven,
        ),
        builder: (all) {
          final List<RiderRating> ratings = _pick(all);
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: ratings.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => RiderRatingTile(rating: ratings[i]),
          );
        },
      ),
    );
  }
}
