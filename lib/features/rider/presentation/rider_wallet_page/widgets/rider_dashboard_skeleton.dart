import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

/// The dashboard while it loads: the summary, the chart and the money flow.
class RiderDashboardSkeleton extends StatelessWidget {
  const RiderDashboardSkeleton({super.key});

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) => const Column(
    spacing: 12,
    children: [
      SkeletonBox(height: 220, borderRadius: _radius),
      SkeletonBox(height: 240, borderRadius: _radius),
      SkeletonBox(height: 260, borderRadius: _radius),
    ],
  );
}
