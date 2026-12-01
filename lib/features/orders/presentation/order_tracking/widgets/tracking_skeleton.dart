import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class TrackingSkeleton extends StatelessWidget {
  const TrackingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Column(
      children: [
        SkeletonBox(
          height: 72,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        SizedBox(height: 16),
        SkeletonBox(
          height: 200,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        SizedBox(height: 12),
        SkeletonBox(
          height: 80,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
        SizedBox(height: 12),
        SkeletonBox(
          height: 80,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ],
    ),
  );
}
