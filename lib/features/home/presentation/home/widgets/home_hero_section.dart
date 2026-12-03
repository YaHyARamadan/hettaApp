import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

const String _skylineAsset =
    'assets/images/onboarding/Alexandria_patterns.webp';
const String _heroRiderAsset =
    'assets/images/onboarding/onboarding_delivery.png';

class HomeHeroSection extends StatelessWidget {
  const HomeHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      child: SizedBox(
        height: 258,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The skyline sits behind the rider, faint, as in the design.
            const PositionedDirectional(
              start: -18,
              end: -18,
              bottom: 0,
              height: 150,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.3,
                  child: Image(
                    image: AssetImage(_skylineAsset),
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: -4,
              bottom: 24,
              width: 236,
              height: 214,
              child: AppNetworkImage(
                source: _heroRiderAsset,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
