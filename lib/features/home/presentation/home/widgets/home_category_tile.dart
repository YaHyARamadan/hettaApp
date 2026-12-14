import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:material_ui/material_ui.dart';

/// A small category card for the home row: the picture with the name
/// inside the card, under it.
class HomeCategoryTile extends StatelessWidget {
  const HomeCategoryTile({super.key, required this.category});

  final Category category;

  static const double width = 76;
  static const double height = 88;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: AppPressable(
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardAll,
          side: BorderSide(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.pushNamed(
            RouteNames.categoryProducts,
            pathParameters: {'categoryId': category.id},
            extra: category.name,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            child: Column(
              children: [
                Expanded(
                  child: AppNetworkImage(
                    source: category.imageUrl,
                    fit: AppNetworkImage.pictureFit(category.imageUrl),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
