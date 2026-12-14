import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/cubit/rider_ratings_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/widgets/rider_ratings_list.dart';
import 'package:material_ui/material_ui.dart';

/// Two tabs of ratings: what customers gave the rider, and what the rider
/// gave customers.
class RiderRatingsSheet extends StatelessWidget {
  const RiderRatingsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => BlocProvider(
      create: (_) => getIt<RiderRatingsCubit>()..load(),
      child: const RiderRatingsSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.riderRatingsTitle,
                style: AppTextStyles.headline,
              ),
            ),
            TabBar(
              tabs: [
                Tab(text: l10n.riderRatingsReceived),
                Tab(text: l10n.riderRatingsGiven),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  RiderRatingsList(received: true),
                  RiderRatingsList(received: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
