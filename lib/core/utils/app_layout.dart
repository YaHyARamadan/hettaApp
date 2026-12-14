import 'package:material_ui/material_ui.dart';

/// Sizes that follow the screen instead of fixed pixels. Designs are drawn
/// for a 390 pt wide phone; [scaled] grows or shrinks a design size with the
/// real width (from small 320 pt phones to the widest 480 pt column), so
/// decorations and side-by-side text never collide on small phones.
extension AppLayout on BuildContext {
  static const double designWidth = 390;

  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// How much wider (above 1) or narrower (below 1) this screen is than the
  /// design, kept between 0.8 and 1.2.
  double get layoutScale => (screenWidth / designWidth).clamp(0.8, 1.2);

  /// A design size in logical pixels, scaled to this screen.
  double scaled(double designSize) => designSize * layoutScale;

  /// Wide enough for a side rail and two columns (tablets, desktop).
  bool get isWide => screenWidth >= 720;
}
