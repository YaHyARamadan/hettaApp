import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder rows while a staff list loads.
class StaffListSkeleton extends StatelessWidget {
  const StaffListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int i = 0; i < 4; i++)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: SkeletonBox(
            height: 96,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
    ],
  );
}
