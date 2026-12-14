import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/features/catalog/presentation/categories/cubit/categories_cubit.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_skeleton.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_browser.dart';
import 'package:material_ui/material_ui.dart';

/// A category page: [header] on top, then the category tabs and the
/// chosen category's places and products, opened from home or a "See
/// all" on [initialCategoryId].
class CategoryBrowserView extends StatelessWidget {
  const CategoryBrowserView({
    super.key,
    required this.header,
    this.initialCategoryId,
    this.bottomBar,
    this.headerPadding = const EdgeInsetsDirectional.fromSTEB(16, 0, 4, 0),
  });

  final Widget header;
  final String? initialCategoryId;
  final Widget? bottomBar;
  final EdgeInsetsGeometry headerPadding;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    bottomNavigationBar: bottomBar,
    body: AppGradientBackground(
      child: Column(
        children: [
          Padding(padding: headerPadding, child: header),
          Expanded(
            child: BlocBuilder<CategoriesCubit, LoadState<List<CategoryShelf>>>(
              builder: (context, state) =>
                  AppLoadStateView<List<CategoryShelf>>(
                    state: state,
                    loading: const CategoriesSkeleton(),
                    onRetry: context.read<CategoriesCubit>().load,
                    builder: (shelves) => CategoryBrowser(
                      categories: [for (final shelf in shelves) shelf.category],
                      initialCategoryId: initialCategoryId,
                    ),
                  ),
            ),
          ),
        ],
      ),
    ),
  );
}
