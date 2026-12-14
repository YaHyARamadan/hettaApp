import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_search_field.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/features/catalog/presentation/categories/cubit/categories_cubit.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_grid.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_header.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_skeleton.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_offer_card.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_shelf_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// The categories tab: the header and search, every category as a small
/// tile, the offers strip, then each category's products behind tabs.
class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final CategoriesCubit cubit = context.read<CategoriesCubit>();
    const EdgeInsets side = EdgeInsets.symmetric(horizontal: 16);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              const Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16, 0, 4, 0),
                child: CategoriesHeader(),
              ),
              Padding(
                padding: side,
                child: AppSearchField(
                  hint: AppLocalizations.of(context).homeSearchHint,
                  readOnly: true,
                  onTap: () => context.pushNamed(RouteNames.search),
                ),
              ),
              const SizedBox(height: 12),
              BlocBuilder<CategoriesCubit, LoadState<List<CategoryShelf>>>(
                builder: (context, state) =>
                    AppLoadStateView<List<CategoryShelf>>(
                      state: state,
                      loading: const CategoriesSkeleton(),
                      onRetry: cubit.load,
                      builder: (shelves) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: side,
                            child: CategoriesGrid(
                              categories: [for (final s in shelves) s.category],
                              onOpen: (category) => context.pushNamed(
                                RouteNames.categoryProducts,
                                pathParameters: {'categoryId': category.id},
                                extra: category.name,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: side,
                            child: CategoryOfferCard(
                              onTap: () => context.pushNamed(RouteNames.offers),
                            ),
                          ),
                          const SizedBox(height: 8),
                          CategoryShelfTabs(
                            shelves: [
                              for (final s in shelves)
                                if (s.products.isNotEmpty) s,
                            ],
                          ),
                        ],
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
