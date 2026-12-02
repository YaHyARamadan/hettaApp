import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_state.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_results_grid.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// The "Search results" header and the results in one of their four states.
/// Returns slivers, so it goes straight into the screen's scroll view.
class SearchResultsSection extends StatelessWidget {
  const SearchResultsSection({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onFilter,
    required this.onAddToCart,
  });

  final SearchState state;
  final VoidCallback onRetry;
  final VoidCallback onFilter;
  final ValueChanged<Product> onAddToCart;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
          sliver: SliverToBoxAdapter(
            child: AppSectionHeader(
              title: l10n.searchResults,
              trailing: IconButton(
                onPressed: onFilter,
                tooltip: l10n.searchFilter,
                icon: const Icon(AppIcons.tune, color: AppColors.onSurface),
              ),
            ),
          ),
        ),
        switch (state.resultsStatus) {
          SearchResultsStatus.loading => const SearchSkeleton(),
          SearchResultsStatus.error => SliverToBoxAdapter(
            child: AppErrorView(
              message: failureMessage(l10n, state.failure!),
              retryLabel: l10n.homeRetry,
              onRetry: onRetry,
            ),
          ),
          SearchResultsStatus.loaded when state.results.isEmpty =>
            SliverToBoxAdapter(
              child: AppEmptyView(
                icon: AppIcons.searchOff,
                message: l10n.searchNoResults(state.query),
              ),
            ),
          SearchResultsStatus.loaded => SearchResultsGrid(
            products: state.results,
            onAddToCart: onAddToCart,
          ),
        },
      ],
    );
  }
}
