import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class ProductDetailsSkeleton extends StatelessWidget {
  const ProductDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(
          height: 240,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        SizedBox(height: 16),
        SkeletonBox(height: 32, width: 200),
        SizedBox(height: 8),
        SkeletonBox(height: 16),
        SizedBox(height: 24),
        SkeletonBox(height: 56),
      ],
    ),
  );
}
