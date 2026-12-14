import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

/// The page's shape while the last application loads.
class CourierApplySkeleton extends StatelessWidget {
  const CourierApplySkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SkeletonBox(width: 72, height: 72),
      SizedBox(height: 16),
      SkeletonBox(height: 28),
      SizedBox(height: 8),
      SkeletonBox(height: 40),
      SizedBox(height: 24),
      SkeletonBox(height: 56),
      SizedBox(height: 8),
      SkeletonBox(height: 56),
      SizedBox(height: 8),
      SkeletonBox(height: 56),
    ],
  );
}
