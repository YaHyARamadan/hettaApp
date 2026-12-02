import 'package:material_ui/material_ui.dart';

const String _skylineAsset = 'assets/images/Alexandria_patterns.png';
const String _riderAsset = 'assets/images/delivery_mann.png';

/// The Alexandria skyline with the rider, at the bottom of the tab.
class ProfileBanner extends StatelessWidget {
  const ProfileBanner({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: [
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          height: 74,
          child: Image.asset(
            _skylineAsset,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            excludeFromSemantics: true,
          ),
        ),
        PositionedDirectional(
          end: -8,
          bottom: 8,
          width: 230,
          height: 110,
          child: Image.asset(
            _riderAsset,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      ],
    ),
  );
}
