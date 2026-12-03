import 'package:material_ui/material_ui.dart';

const String _riderAsset = 'assets/images/delivery_mann.png';

/// The rider, at the bottom of the tab.
class ProfileBanner extends StatelessWidget {
  const ProfileBanner({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: [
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
