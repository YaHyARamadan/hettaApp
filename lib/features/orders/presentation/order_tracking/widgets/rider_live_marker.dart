import 'package:flutter_animate/flutter_animate.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_map_marker.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's pin with a soft ring pulsing out of it, so the eye finds the
/// live point on the map at once.
class RiderLiveMarker extends StatelessWidget {
  const RiderLiveMarker({super.key});

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        if (!still)
          Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success.withValues(alpha: 0.35),
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(0.6, 0.6),
                end: const Offset(1.6, 1.6),
                duration: 1400.ms,
                curve: Curves.easeOut,
              )
              .fadeOut(duration: 1400.ms),
        const SizedBox.square(
          dimension: 40,
          child: AppMapMarker(
            icon: AppIcons.delivery,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}
