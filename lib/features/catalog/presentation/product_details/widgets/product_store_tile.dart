import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/catalog/domain/entities/product_store.dart';
import 'package:material_ui/material_ui.dart';

/// "From (restaurant)": the place the product comes from; opens its page.
class ProductStoreTile extends StatelessWidget {
  const ProductStoreTile({super.key, required this.store});

  final ProductStore store;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.productOpenStore(store.name),
      excludeSemantics: true,
      child: AppSurfaceCard(
        borderRadius: 16,
        padding: const EdgeInsets.all(12),
        onTap: () => context.pushNamed(
          RouteNames.store,
          pathParameters: {'storeId': store.id},
        ),
        child: Row(
          children: [
            ClipOval(
              child: store.logoUrl.isEmpty
                  ? Container(
                      width: 40,
                      height: 40,
                      color: AppColors.primary,
                      child: const Icon(
                        AppIcons.storefront,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : AppNetworkImage(
                      source: store.logoUrl,
                      width: 40,
                      height: 40,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.productSoldBy,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink700,
                    ),
                  ),
                  Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            Icon(AppIcons.chevronForward, color: AppColors.ink500),
          ],
        ),
      ),
    );
  }
}
