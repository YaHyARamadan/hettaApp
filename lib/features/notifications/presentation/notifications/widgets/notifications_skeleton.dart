import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int index = 0; index < 5; index++)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: SkeletonBox(
            height: 80,
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
    ],
  );
}
