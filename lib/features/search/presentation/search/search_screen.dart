import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_cubit.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_state.dart';
import 'package:hetta/features/search/presentation/search/widgets/popular_searches_section.dart';
import 'package:hetta/features/search/presentation/search/widgets/recent_searches_section.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_results_section.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_top_bar.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.cubit});

  /// Injected in tests; the app resolves the cubit from get_it.
  final SearchCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<SearchCubit>(
      create: (_) => (cubit ?? getIt<SearchCubit>())..start(languageCode),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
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

  void _showComingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).comingSoon)),
      );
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
                          onFilter: _showComingSoon,
                          onAddToCart: (_) => _showComingSoon(),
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
