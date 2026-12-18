import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_cubit.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_state.dart';
import 'package:hetta/features/search/presentation/search/widgets/popular_searches_section.dart';
import 'package:hetta/features/search/presentation/search/widgets/recent_searches_section.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_results_section.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_top_bar.dart';
import 'package:material_ui/material_ui.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => SearchViewState();
}

class SearchViewState extends State<SearchView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Fills the field with a tapped suggestion and searches for it.
  void _searchFor(String term) {
    _controller.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    FocusScope.of(context).unfocus();
    context.read<SearchCubit>().submit(term);
  }

  void _addToCart(Product product) {
    context.read<CartCubit>().add(product);
    AppSnackBar.success(context, AppLocalizations.of(context).productAdded);
  }

  @override
  Widget build(BuildContext context) {
    final SearchCubit cubit = context.read<SearchCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: Column(
          children: [
            SearchTopBar(
              controller: _controller,
              onChanged: cubit.onQueryChanged,
              onSubmitted: cubit.submit,
            ),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (BuildContext context, SearchState state) =>
                    CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        if (state.recentSearches.isNotEmpty)
                          SliverToBoxAdapter(
                            child: RecentSearchesSection(
                              searches: state.recentSearches,
                              onSelect: _searchFor,
                              onClear: cubit.clearRecentSearches,
                            ),
                          ),
                        if (state.popularSearches.isNotEmpty)
                          SliverToBoxAdapter(
                            child: PopularSearchesSection(
                              searches: state.popularSearches,
                              onSelect: _searchFor,
                            ),
                          ),
                        SearchResultsSection(
                          state: state,
                          onRetry: cubit.retry,
                          onAddToCart: _addToCart,
                          onSort: cubit.setSort,
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 32)),
                      ],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
