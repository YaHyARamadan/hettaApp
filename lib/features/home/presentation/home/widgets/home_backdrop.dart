import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:hetta/core/widgets/app_city_skyline.dart';
import 'package:material_ui/material_ui.dart';

/// Home's moving backdrop: the drifting brand glow behind the header and
/// Alexandria's skyline at the bottom. The scroll runs over it, edge to
/// edge (the header sits under the status bar).
class HomeBackdrop extends StatelessWidget {
  const HomeBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width.clamp(0, 480);
    return ColoredBox(
      color: AppColors.page,
      child: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 460,
            child: AppAmbientMotion(),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: width * 0.34,
            child: const AppCitySkyline(),
          ),
          child,
        ],
      ),
    );
  }
}
