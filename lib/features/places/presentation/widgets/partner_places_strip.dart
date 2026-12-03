import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/cubit/places_cubit.dart';
import 'package:hetta/features/places/presentation/widgets/partner_place_card.dart';
import 'package:material_ui/material_ui.dart';

/// The partner places of a category, side by side. Tapping one starts an
/// "order anything" request from that place. Shows nothing when there are
/// none.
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
          if (state is! Loaded<List<PartnerPlace>> || state.data.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.placesPartners,
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.data.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => PartnerPlaceCard(
                    place: state.data[index],
                    onTap: () => context.pushNamed(
                      RouteNames.store,
                      pathParameters: {'storeId': state.data[index].id},
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}
