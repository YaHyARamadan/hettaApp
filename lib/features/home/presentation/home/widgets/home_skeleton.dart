import 'package:hetta/features/home/presentation/home/widgets/home_categories_skeleton.dart';
import 'package:hetta/features/home/presentation/home/widgets/offer_skeleton.dart';
import 'package:hetta/features/home/presentation/home/widgets/product_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholders shaped like the top of the page: categories, a banner and
/// a row of products.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      HomeCategoriesSkeleton(),
      SizedBox(height: 16),
      OfferSkeleton(),
      ProductSkeleton(),
    ],
  );
}
