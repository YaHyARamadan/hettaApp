import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:material_ui/material_ui.dart';

/// A heart that adds or removes [product] from the favorites. The new state
/// shows at once with a small bounce; a failed save puts it back and says so.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocSelector<FavoritesCubit, FavoritesState, bool>(
      selector: (FavoritesState state) => state.isFavorite(product.id),
      builder: (BuildContext context, bool isFavorite) => IconButton(
        tooltip: l10n.productFavorite,
        isSelected: isFavorite,
        onPressed: () {
          HapticFeedback.lightImpact();
          context.read<FavoritesCubit>().toggle(product);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  isFavorite ? l10n.favoriteRemoved : l10n.favoriteAdded,
                ),
              ),
            );
        },
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isFavorite ? AppIcons.favoriteFilled : AppIcons.favorite,
            key: ValueKey<bool>(isFavorite),
            color: isFavorite ? AppColors.error : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
