import 'package:hetta/features/cart/cart.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

/// Logo with search and cart actions, then the tab title.
class CategoriesHeader extends StatelessWidget {
  const CategoriesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const HettaLogo(width: 62, height: 48, excludeFromSemantics: true),
            const Spacer(),
            IconButton(
              tooltip: l10n.homeSearchHint,
              onPressed: () => context.pushNamed(RouteNames.search),
              icon: const Icon(AppIcons.search, color: AppColors.onSurface),
            ),
            const CartIconButton(),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.categoriesTitle,
                    style: AppTextStyles.display.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    l10n.categoriesSubtitle,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const Image(
              image: AssetImage('assets/images/products/basket.png'),
              width: 120,
              height: 100,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ],
    );
  }
}
