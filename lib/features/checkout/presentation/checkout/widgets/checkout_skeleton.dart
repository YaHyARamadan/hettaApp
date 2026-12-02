import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class CheckoutSkeleton extends StatelessWidget {
  const CheckoutSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [
        SkeletonBox(
          height: 112,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        SizedBox(height: 12),
        SkeletonBox(
          height: 64,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        SizedBox(height: 24),
        SkeletonBox(
          height: 88,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        SizedBox(height: 12),
        SkeletonBox(
          height: 88,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ],
    ),
  );
}
