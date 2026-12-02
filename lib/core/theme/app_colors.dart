import 'package:flutter/painting.dart';

/// Brand palette. `primary` is the brand yellow; every other value is a
/// placeholder until the final palette is defined.
abstract final class AppColors {
  static const Color primary = Color(0xFFFFC107); // brand yellow

  /// [primary] with its HSL lightness lowered by 6%. Derived, never set by
  /// hand, so it follows [primary] whenever that changes.
  static final Color primaryDeep = () {
    final HSLColor hsl = HSLColor.fromColor(primary);
    return hsl.withLightness((hsl.lightness - 0.06).clamp(0.0, 1.0)).toColor();
  }();

  /// Placeholder orange, used for the title underlines.
  static const Color accent = Color(0xFFF4511E);
  static const Color onPrimary = Color(0xFF111111);
  static const Color secondary = Color(0xFF111111); // brand black
  static final Color primarySoft = Color.lerp(
    primary,
    const Color(0xFFFFFFFF),
    0.55,
  )!;
  static final Color surfaceCream = Color.lerp(
    primary,
    const Color(0xFFFFFFFF),
    0.9,
  )!;
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFFFFFF); // white
  static const Color error = Color(0xFFD32F2F);

  /// Confirmations: order placed, delivered.
  static const Color success = Color(0xFF27AE60);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF111111);
  static const Color shadow = Color(0x26000000);
}
