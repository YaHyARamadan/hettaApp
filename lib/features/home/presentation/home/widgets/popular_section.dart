import 'package:hetta/features/home/presentation/home/widgets/home_product_card.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

class PopularSection extends StatelessWidget {
  const PopularSection({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.homePopularNow,
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextButton.icon(
                onPressed: () => context.goNamed(RouteNames.categories),
                icon: const Icon(AppIcons.arrowForward, size: 18),
                label: Text(l10n.homeSeeAll),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onPrimary,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 190,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double cardWidth = ((constraints.maxWidth - 36) / 3.5)
                  .clamp(112.0, 158.0);
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                scrollDirection: Axis.horizontal,
                itemCount: products.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) => SizedBox(
                  width: cardWidth,
                  child: HomeProductCard(product: products[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
