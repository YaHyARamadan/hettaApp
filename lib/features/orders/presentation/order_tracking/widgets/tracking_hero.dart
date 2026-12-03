import 'package:material_ui/material_ui.dart';

const String _riderAsset = 'assets/images/delivery_mann.png';

/// The rider-on-scooter illustration .
class TrackingHero extends StatelessWidget {
  const TrackingHero({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: [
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
