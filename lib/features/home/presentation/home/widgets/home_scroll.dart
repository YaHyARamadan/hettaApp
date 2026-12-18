import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_state.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_categories_row.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_greeting.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_header.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_product_tabs.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_search_bar.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_skeleton.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_vouchers_strip.dart';
import 'package:hetta/features/home/presentation/home/widgets/offers_carousel.dart';
import 'package:hetta/features/home/presentation/home/widgets/order_anything_card.dart';
import 'package:hetta/features/places/presentation/widgets/nearby_places_section.dart';
import 'package:material_ui/material_ui.dart';

/// The home page, top to bottom: search, categories, banners, "order
/// anything", the products behind tabs, coupons and places nearby.
class HomeScroll extends StatelessWidget {
  const HomeScroll({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final HomeContent? content = switch (state) {
      HomeLoaded(:final content) => content,
      _ => null,
    };
    final bool loading = state is HomeInitial || state is HomeLoading;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: HomeHeader(content: content, loading: loading),
        ),
        const SliverToBoxAdapter(child: HomeGreeting()),
        const SliverToBoxAdapter(child: HomeSearchBar()),
        if (state case HomeError(:final failure))
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppErrorView(
              failure: failure,
              onRetry: () => context.read<HomeCubit>().loadHome(
                Localizations.localeOf(context).languageCode,
              ),
            ),
          )
        else if (loading)
          const SliverToBoxAdapter(child: HomeSkeleton())
        else if (content != null) ...[
          if (content.categories.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: HomeCategoriesRow(categories: content.categories),
              ),
            ),
          if (content.offers.isNotEmpty)
            SliverToBoxAdapter(child: OffersCarousel(offers: content.offers)),
          const SliverToBoxAdapter(child: OrderAnythingCard()),
          SliverToBoxAdapter(
            child: HomeProductTabs(
              popular: content.popularProducts,
              discounted: content.discountedProducts,
            ),
          ),
          if (content.vouchers.isNotEmpty)
            SliverToBoxAdapter(
              child: HomeVouchersStrip(vouchers: content.vouchers),
            ),
          SliverToBoxAdapter(
            child: NearbyPlacesSection(from: content.userPoint),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}
