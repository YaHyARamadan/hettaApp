import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_hero_banner.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:hetta/features/favorites/presentation/favorites/widgets/craving_banner.dart';
import 'package:hetta/features/favorites/presentation/favorites/widgets/favorites_grid.dart';
import 'package:hetta/features/favorites/presentation/favorites/widgets/favorites_skeleton.dart';
import 'package:material_ui/material_ui.dart';

const String _heroAsset = 'assets/images/auth/signup_mascot.png';

/// The user's favorite products. The favorites live in the app-wide
/// FavoritesCubit, so a heart tapped elsewhere shows up here at once.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String languageCode = Localizations.localeOf(context).languageCode;
    if (_languageCode == languageCode) return;
    _languageCode = languageCode;
    // Refresh in the background when the page opens; the saved list shows
    // meanwhile.
    context.read<FavoritesCubit>().load(languageCode, silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FavoritesCubit cubit = context.read<FavoritesCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: BlocBuilder<FavoritesCubit, FavoritesState>(
          builder: (BuildContext context, FavoritesState state) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              AppBackHeader(title: l10n.favoritesTitle),
              AppHeroBanner(
                title: l10n.favoritesTitle,
                subtitle: l10n.favoritesSubtitle,
                imageAsset: _heroAsset,
              ),
              const SizedBox(height: 16),
              switch (state.status) {
                FavoritesStatus.initial ||
                FavoritesStatus.loading => const FavoritesSkeleton(),
                FavoritesStatus.error => AppErrorView(
                  message: failureMessage(l10n, state.failure!),
                  retryLabel: l10n.homeRetry,
                  onRetry: () => cubit.load(_languageCode ?? 'ar'),
                ),
                FavoritesStatus.loaded when state.products.isEmpty =>
                  AppEmptyView(
                    icon: AppIcons.favorite,
                    message:
                        '${l10n.favoritesEmptyTitle}\n${l10n.favoritesEmpty}',
                    actionLabel: l10n.favoritesBrowse,
                    onAction: () => context.goNamed(RouteNames.categories),
                  ),
                FavoritesStatus.loaded => Column(
                  children: [
                    FavoritesGrid(products: state.products),
                    const SizedBox(height: 16),
                    CravingBanner(
                      onBrowse: () => context.goNamed(RouteNames.categories),
                    ),
                  ],
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}
