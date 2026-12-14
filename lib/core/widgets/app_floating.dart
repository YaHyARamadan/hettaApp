import 'package:flutter_animate/flutter_animate.dart';
import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Lets an illustration bob gently up and down, as if floating. Still under
/// reduced motion (and in widget tests).
class AppFloating extends StatelessWidget {
  const AppFloating({super.key, required this.child, this.distance = 6});

  final Widget child;

  /// How far it travels up and down, in logical pixels.
  final double distance;

  @override
  Widget build(BuildContext context) {
    if (!AppAmbientMotion.enabled || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return child
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(
          begin: -distance,
          end: distance,
          duration: 2400.ms,
          curve: Curves.easeInOutSine,
        );
  }
}
