import 'package:material_ui/material_ui.dart';

const String _patternAsset =
    'assets/images/onboarding/Alexandria_patterns.webp';
const String _riderAsset = 'assets/images/delivery_mann.png';

/// The rider-on-scooter illustration over the Alexandria skyline.
class TrackingHero extends StatelessWidget {
  const TrackingHero({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.35,
            child: Image.asset(
              _patternAsset,
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              excludeFromSemantics: true,
            ),
          ),
        ),
        Image.asset(
          _riderAsset,
          height: 192,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ],
    ),
  );
}
