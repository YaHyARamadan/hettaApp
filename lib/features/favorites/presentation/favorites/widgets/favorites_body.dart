import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_illustrations.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:hetta/features/favorites/presentation/favorites/widgets/craving_banner.dart';
import 'package:hetta/features/favorites/presentation/favorites/widgets/favorites_grid.dart';
import 'package:hetta/features/favorites/presentation/favorites/widgets/favorites_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// The favorites in each state: loading, error, empty and the grid.
class FavoritesBody extends StatelessWidget {
  const FavoritesBody({super.key, required this.state, required this.onRetry});

  final FavoritesState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return switch (state.status) {
      FavoritesStatus.initial ||
      FavoritesStatus.loading => const FavoritesSkeleton(),
      FavoritesStatus.error => AppErrorView(
        failure: state.failure!,
        onRetry: onRetry,
      ),
      FavoritesStatus.loaded when state.products.isEmpty => AppEmptyView(
        imageAsset: AppIllustrations.emptyBox,
        title: l10n.favoritesEmptyTitle,
        message: l10n.favoritesEmpty,
        actionLabel: l10n.favoritesBrowse,
        onAction: () => context.goNamed(RouteNames.categories),
      ),
      FavoritesStatus.loaded => Column(
        children: [
          FavoritesGrid(products: state.products),
          const SizedBox(height: 16),
          CravingBanner(onBrowse: () => context.goNamed(RouteNames.categories)),
        ],
      ),
    };
  }
}
