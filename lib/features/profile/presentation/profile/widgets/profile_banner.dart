import 'package:hetta/core/widgets/app_city_skyline.dart';
import 'package:hetta/core/widgets/illustrations/app_looping_art.dart';
import 'package:hetta/core/widgets/illustrations/scooter_painter.dart';
import 'package:material_ui/material_ui.dart';

/// The bottom of the account tab: a Hetta rider rides along the corniche,
/// in front of Alexandria's skyline.
class ProfileBanner extends StatelessWidget {
  const ProfileBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: 150,
      child: Stack(
        children: [
          const Positioned.fill(child: AppCitySkyline(opacity: 0.35)),
          PositionedDirectional(
            end: 12,
            bottom: 4,
            child: AppLoopingArt(
              size: const Size(170, 102),
              period: const Duration(seconds: 2),
              painter: (loop) => ScooterPainter(loop, facingStart: rtl),
            ),
          ),
        ],
      ),
    );
  }
}
