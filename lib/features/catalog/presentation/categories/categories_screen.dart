import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/catalog/presentation/categories/cubit/categories_cubit.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_grid.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_header.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_skeleton.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_offer_card.dart';
import 'package:material_ui/material_ui.dart';

/// The categories tab: every category, then the current offer.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CategoriesCubit>(
      create: (_) => getIt<CategoriesCubit>(param1: lang)..load(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  @override
  Widget build(BuildContext context) {
    final CategoriesCubit cubit = context.read<CategoriesCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const CategoriesHeader(),
              const SizedBox(height: 16),
              BlocBuilder<CategoriesCubit, LoadState<List<Category>>>(
                builder: (context, state) => AppLoadStateView<List<Category>>(
                  state: state,
                  loading: const CategoriesSkeleton(),
                  onRetry: cubit.load,
                  builder: (categories) => CategoriesGrid(
                    categories: categories,
                    onOpen: (category) => context.pushNamed(
                      RouteNames.categoryProducts,
                      pathParameters: {'categoryId': category.id},
                      extra: category.name,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CategoryOfferCard(
                onTap: () => context.pushNamed(
                  RouteNames.categoryProducts,
                  pathParameters: {'categoryId': 'food'},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
