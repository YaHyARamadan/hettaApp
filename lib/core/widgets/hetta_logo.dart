import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The single shared Hetta logo asset used by onboarding, splash-adjacent
/// surfaces and authentication.
class HettaLogo extends StatelessWidget {
  const HettaLogo({
    super.key,
    this.width,
    this.height,
    this.excludeFromSemantics = false,
  });

  static const String assetPath = 'assets/branding/hetta_logo.svg';

  final double? width;
  final double? height;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    assetPath,
    width: width,
    height: height,
    fit: BoxFit.contain,
    excludeFromSemantics: excludeFromSemantics,
  );
}
