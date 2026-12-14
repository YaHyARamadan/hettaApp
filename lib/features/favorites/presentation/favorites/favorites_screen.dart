import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_illustrations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_hero_banner.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:hetta/features/favorites/presentation/favorites/widgets/favorites_body.dart';
import 'package:material_ui/material_ui.dart';

const String _heroAsset = AppIllustrations.heartMascot;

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
              FavoritesBody(
                state: state,
                onRetry: () => cubit.load(_languageCode ?? 'ar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
