import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/cubit/places_cubit.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/features/places/presentation/widgets/nearby_place_card.dart';
import 'package:material_ui/material_ui.dart';

/// The partner places of a category, side by side, each opening its page.
/// Shows nothing when there are none.
class PartnerPlacesStrip extends StatelessWidget {
  const PartnerPlacesStrip({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => getIt<PlacesCubit>(param1: categoryId)..load(),
      child: BlocBuilder<PlacesCubit, LoadState<List<PartnerPlace>>>(
        builder: (context, state) {
          // Admins also get hidden places; customers see the open ones.
          final List<PartnerPlace> places = switch (state) {
            Loaded(:final data) => [
              for (final p in data)
                if (p.active) p,
            ],
            _ => const [],
          };
          if (places.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.placesPartners,
                style: AppTextStyles.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: NearbyPlaceCard.imageHeight + 68,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: places.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) => NearbyPlaceCard(
                    nearby: NearbyPlace(place: places[index]),
                    onTap: () => context.pushNamed(
                      RouteNames.store,
                      pathParameters: {'storeId': places[index].id},
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}
