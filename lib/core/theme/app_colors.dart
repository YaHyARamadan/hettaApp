import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';

/// Brand palette. `primary` is the brand yellow; every other value is a
/// placeholder until the final palette is defined.
abstract final class AppColors {
  /// True while the dark look is on. Set once per theme change by the app
  /// root (see [apply]); every neutral below follows it, so a screen built
  /// after the change is fully in the new look.
  static bool _dark = false;
  static bool get isDark => _dark;

  static void apply(Brightness brightness) =>
      _dark = brightness == Brightness.dark;

  /// The brand's dark ink, the same in both looks: splash, the dark offer
  /// cards and other surfaces that are dark on purpose.
  static const Color inkSolid = Color(0xFF16181D);

  /// Main buttons: dark ink in the light look, the brand yellow at night.
  static Color get action => _dark ? primary : inkSolid;
  static Color get onAction => _dark ? onPrimary : onSecondary;

  /// An icon on a main button: the brand yellow on dark ink, dark ink on the
  /// yellow button at night.
  static Color get actionIcon => _dark ? onPrimary : primary;

  /// Rating stars: yellow reads on dark pages; on white it is too faint
  /// (1.6:1), so the brand orange (3.5:1) takes its place.
  static Color get star => _dark ? primary : accent;

  static const Color primary = Color(0xFFFFC107); // brand yellow

  /// [primary] with its HSL lightness lowered by 6%. Derived, never set by
  /// hand, so it follows [primary] whenever that changes.
  static final Color primaryDeep = () {
    final HSLColor hsl = HSLColor.fromColor(primary);
    return hsl.withLightness((hsl.lightness - 0.06).clamp(0.0, 1.0)).toColor();
  }();

  /// The brand yellow dark enough to read as text or an icon on a card.
  static Color get primaryInk => readableOn(surface, primary);

  /// Placeholder orange, used for the title underlines.
  static const Color accent = Color(0xFFF4511E);
  static const Color onPrimary = Color(0xFF111111);
  static const Color secondary = Color(0xFF111111); // brand black
  /// A pale tint of the brand for selected chips and small highlights.
  static Color get primarySoft =>
      _dark ? const Color(0xFF3A3112) : const Color(0xFFFFF1C2);

  /// The quiet grey of fields, chips and inner surfaces on a white page.
  static Color get surfaceCream =>
      _dark ? const Color(0xFF22262E) : const Color(0xFFF4F4F6);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static Color get background =>
      _dark ? const Color(0xFF0F1115) : const Color(0xFFFFFFFF); // white
  static const Color error = Color(0xFFD32F2F);

  /// Confirmations: order placed, delivered.
  static const Color success = Color(0xFF27AE60);
  static const Color onError = Color(0xFFFFFFFF);
  static Color get surface =>
      _dark ? const Color(0xFF181B21) : const Color(0xFFFFFFFF);
  static Color get onSurface =>
      _dark ? const Color(0xFFF2F3F5) : const Color(0xFF16181D);

  // ───────────── Neutrals: text, lines and pages. Yellow stays for actions.
  static Color get page =>
      _dark ? const Color(0xFF0F1115) : const Color(0xFFF7F7F9);
  static Color get line =>
      _dark ? const Color(0xFF2B3039) : const Color(0xFFE8E8EC);
  static Color get ink900 =>
      _dark ? const Color(0xFFF2F3F5) : const Color(0xFF16181D);
  static Color get ink700 =>
      _dark ? const Color(0xFFCDD0D6) : const Color(0xFF3A3D45);
  static Color get ink500 =>
      _dark ? const Color(0xFF9BA1AC) : const Color(0xFF6B6F7A);
  static Color get ink300 =>
      _dark ? const Color(0xFF5F6571) : const Color(0xFFA9ADB6);
  static Color get ink100 =>
      _dark ? const Color(0xFF1F232A) : const Color(0xFFECEDF0);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF2563EB);
  static Color get shadow =>
      _dark ? const Color(0x66000000) : const Color(0x14101828);

  /// Offer banner styles the owner can pick, besides yellow and cream.
  static const Color offerRed = Color(0xFFE53935);
  static const Color offerGreen = Color(0xFF2E7D32);
  static const Color offerGreenLight = Color(0xFF43A047);
  static const Color offerDarkLight = Color(0xFF2B2B2B);

  // ───────────── Role palettes: each side of the app has its own look.

  /// Rider: night black with the brand yellow, built for the road.
  static const Color riderInk = Color(0xFF15171C);
  static const Color riderInkSoft = Color(0xFF262A33);
  static const Color riderTile = Color(0xFFFFF4CC);

  /// Admin and managers: calm navy on cool grey, for dense data.
  static const Color adminInk = Color(0xFF1B2540);
  static Color get adminSurface =>
      _dark ? const Color(0xFF12151C) : const Color(0xFFF3F5F9);
  static Color get adminLine =>
      _dark ? const Color(0xFF2A3142) : const Color(0xFFDDE2EC);
  static const Color adminAccent = Color(0xFF3D5AFE);

  /// Customer service: the admin family with a calm blue.
  static const Color supportAccent = Color(0xFF0288D1);

  // ───────────── Readable tints

  /// [tint] at [alpha] over the card surface: the fill of a tinted chip.
  static Color tintFill(Color tint, {double alpha = 0.15, Color? over}) =>
      Color.alphaBlend(tint.withValues(alpha: alpha), over ?? surface);

  /// [tint] made dark enough (light look) or light enough (dark look) to read
  /// at 4.5:1 on [background], keeping its hue. Status chips, badges and
  /// other tinted labels use it so their text passes WCAG AA in both looks.
  static Color readableOn(Color background, Color tint) {
    final double paper = background.computeLuminance();
    final bool darken = paper > 0.18;
    HSLColor hsl = HSLColor.fromColor(tint);
    for (int step = 0; step < 40; step++) {
      final Color ink = hsl.toColor();
      if (_contrast(ink.computeLuminance(), paper) >= 4.5) return ink;
      final double lightness = hsl.lightness + (darken ? -0.025 : 0.025);
      if (lightness <= 0 || lightness >= 1) break;
      hsl = hsl.withLightness(lightness);
    }
    return darken ? inkSolid : const Color(0xFFFFFFFF);
  }

  static double _contrast(double a, double b) =>
      ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
}
