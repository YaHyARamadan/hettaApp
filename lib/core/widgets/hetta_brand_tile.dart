import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

/// The brand mark as the app icon draws it: the logo on a rounded yellow
/// tile with a soft lift. Used on the splash and at the top of sign-in.
class HettaBrandTile extends StatelessWidget {
  const HettaBrandTile({super.key, this.size = 88, this.heroTag});

  final double size;

  /// Set to fly the tile between pages.
  final Object? heroTag;

  static const String defaultHeroTag = 'hetta-brand-tile';

  @override
  Widget build(BuildContext context) {
    final Widget tile = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.35),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: const HettaLogo(excludeFromSemantics: true, onBrand: true),
    );
    return heroTag == null ? tile : Hero(tag: heroTag!, child: tile);
  }
}
