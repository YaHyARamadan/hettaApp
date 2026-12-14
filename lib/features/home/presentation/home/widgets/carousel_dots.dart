import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:material_ui/material_ui.dart';

/// Page dots under a carousel; the current one stretches into a bar.
class CarouselDots extends StatelessWidget {
  const CarouselDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (int index = 0; index < count; index++)
        AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: index == current ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: index == current ? AppColors.ink900 : AppColors.ink100,
            borderRadius: AppRadii.pill,
          ),
        ),
    ],
  );
}
