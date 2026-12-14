import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/features/places/presentation/cubit/nearby_places_cubit.dart';
import 'package:hetta/features/places/presentation/widgets/nearby_place_card.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:material_ui/material_ui.dart';

/// "Restaurants and shops near you" on the home page, closest first.
/// Shows nothing when there are none or they fail to load: the rest of the
/// page still works.
class NearbyPlacesSection extends StatelessWidget {
  const NearbyPlacesSection({super.key, this.from});

  /// Where the customer is; without it the best rated places show.
  final GeoPoint? from;

  static const double _height = NearbyPlaceCard.imageHeight + 76;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(from),
    create: (_) => getIt<NearbyPlacesCubit>(param1: from)..load(),
    child: BlocBuilder<NearbyPlacesCubit, LoadState<List<NearbyPlace>>>(
      builder: (context, state) => switch (state) {
        Loading() => _frame(
          context,
          ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 2,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, _) =>
                const SkeletonBox(width: NearbyPlaceCard.width),
          ),
        ),
        Loaded(:final data) when data.isNotEmpty => _frame(
          context,
          ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: data.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => AppStaggerIn(
              index: index,
              child: NearbyPlaceCard(
                nearby: data[index],
                onTap: () => context.pushNamed(
                  RouteNames.store,
                  pathParameters: {'storeId': data[index].place.id},
                ),
              ),
            ),
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    ),
  );

  Widget _frame(BuildContext context, Widget list) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: AppSectionHeader(
          title: AppLocalizations.of(context).homeNearbyTitle,
        ),
      ),
      SizedBox(height: _height, child: list),
    ],
  );
}
