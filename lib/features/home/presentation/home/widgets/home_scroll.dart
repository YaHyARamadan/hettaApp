import 'package:hetta/features/home/presentation/home/widgets/home_header.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_hero_section.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_search_bar.dart';
import 'package:hetta/features/home/presentation/home/widgets/categories_section.dart';
import 'package:hetta/features/home/presentation/home/widgets/offers_carousel.dart';
import 'package:hetta/features/home/presentation/home/widgets/popular_section.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_state.dart';
import 'package:hetta/features/home/presentation/home/widgets/order_anything_card.dart';
import 'package:material_ui/material_ui.dart';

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
        SliverToBoxAdapter(child: HomeHeroSection()),
        SliverToBoxAdapter(child: HomeSearchBar()),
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
              child: CategoriesSection(categories: content.categories),
            ),
          const SliverToBoxAdapter(child: OrderAnythingCard()),
          if (content.offers.isNotEmpty)
            SliverToBoxAdapter(child: OffersCarousel(offers: content.offers)),
          if (content.popularProducts.isNotEmpty)
            SliverToBoxAdapter(
              child: PopularSection(products: content.popularProducts),
            ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}
