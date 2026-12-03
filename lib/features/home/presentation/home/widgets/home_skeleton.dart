import 'package:hetta/features/home/presentation/home/widgets/product_skeleton.dart';
import 'package:hetta/features/home/presentation/home/widgets/offer_skeleton.dart';
import 'package:hetta/features/home/presentation/home/widgets/category_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholders shaped like the page's three sections.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [CategorySkeleton(), OfferSkeleton(), ProductSkeleton()],
  );
}
