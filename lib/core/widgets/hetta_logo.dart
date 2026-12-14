import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The Hetta mark: a bold H with three little lines calling out beside it.
/// One picture, [assetPath], is the only place its shape lives; it is drawn
/// in the color the surface needs, so it reads on light, dark and yellow.
class HettaLogo extends StatelessWidget {
  const HettaLogo({
    super.key,
    this.width,
    this.height,
    this.excludeFromSemantics = false,
    this.onBrand = false,
  });

  static const String assetPath = 'assets/branding/hetta_mark.png';

  final double? width;
  final double? height;
  final bool excludeFromSemantics;

  /// Drawn on the brand yellow: always ink, in both looks.
  final bool onBrand;

  @override
  Widget build(BuildContext context) => Image.asset(
    assetPath,
    width: width,
    height: height,
    fit: BoxFit.contain,
    color: onBrand ? AppColors.inkSolid : AppColors.onSurface,
    colorBlendMode: BlendMode.srcIn,
    excludeFromSemantics: excludeFromSemantics,
    semanticLabel: excludeFromSemantics ? null : 'Hetta',
  );
}
