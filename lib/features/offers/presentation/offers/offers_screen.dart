import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_illustrations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_hero_banner.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:hetta/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offers_grid.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offers_skeleton.dart';
import 'package:material_ui/material_ui.dart';

const String _heroAsset = AppIllustrations.waiterMascot;

/// The current offers.
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<OffersCubit>(
      create: (_) => getIt<OffersCubit>(param1: lang)..load(),
      child: const _OffersView(),
    );
  }
}

class _OffersView extends StatelessWidget {
  const _OffersView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OffersCubit cubit = context.read<OffersCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              AppBackHeader(title: l10n.offersTitle),
              AppHeroBanner(
                title: l10n.offersTitle,
                subtitle: l10n.offersSubtitle,
                imageAsset: _heroAsset,
              ),
              const SizedBox(height: 16),
              BlocBuilder<OffersCubit, LoadState<List<Offer>>>(
                builder: (context, state) => AppLoadStateView<List<Offer>>(
                  state: state,
                  loading: const OffersSkeleton(),
                  onRetry: cubit.load,
                  isEmpty: (offers) => offers.isEmpty,
                  empty: AppEmptyView(
                    icon: AppIcons.offer,
                    message: l10n.offersEmpty,
                  ),
                  builder: (offers) => OffersGrid(
                    offers: offers,
                    onOrder: (_) => context.goNamed(RouteNames.categories),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
