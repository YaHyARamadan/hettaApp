import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_hero_banner.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

const String _mascotAsset = 'assets/images/onboarding/onboarding_delivery.png';

/// Back, logo and search on top, then the category title with the mascot.
class CategoryHeader extends StatelessWidget {
  const CategoryHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            const BackButton(color: AppColors.onSurface),
            const Spacer(),
            const HettaLogo(width: 56, height: 44, excludeFromSemantics: true),
            const Spacer(),
            IconButton(
              tooltip: l10n.homeSearchHint,
              onPressed: () => context.pushNamed(RouteNames.search),
              icon: const Icon(AppIcons.search, color: AppColors.onSurface),
            ),
          ],
        ),
        AppHeroBanner(
          title: title,
          subtitle: l10n.productsSubtitle,
          imageAsset: _mascotAsset,
        ),
      ],
    );
  }
}
