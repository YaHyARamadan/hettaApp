import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

/// App typography: one family, IBM Plex Sans Arabic, which draws Arabic and
/// Latin from the same design. Four working sizes (12, 14, 17, 22) plus a
/// display size, with numbers set tabular so prices line up.
///
/// Colors are left out on purpose: pass a color from the current theme so
/// text stays readable in every theme.
abstract final class AppTextStyles {
  static final String fontFamily =
      GoogleFonts.ibmPlexSansArabic().fontFamily ?? 'IBMPlexSansArabic';

  /// Kept for callers that ask for the Arabic family by name.
  static String get arabicFontFamily => fontFamily;

  static const List<FontFeature> _numbers = [FontFeature.tabularFigures()];

  /// The brand wordmark.
  static final TextStyle wordmark = _plex(96, FontWeight.w700, 1);

  static final TextStyle display = _plex(28, FontWeight.w700, 1.25);
  static final TextStyle headline = _plex(22, FontWeight.w700, 1.3);
  static final TextStyle title = _plex(17, FontWeight.w600, 1.35);
  static final TextStyle body = _plex(14, FontWeight.w400, 1.5);
  static final TextStyle caption = _plex(12, FontWeight.w500, 1.4);

  /// Prices and counters.
  static final TextStyle price = _plex(15, FontWeight.w700, 1.2);

  /// Text and outlined buttons. A button's text style replaces the page's
  /// instead of adding to it, so it must name the font itself.
  static final TextStyle button = _plex(14, FontWeight.w700, 1.3);

  static TextStyle _plex(double size, FontWeight weight, double height) =>
      GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        fontWeight: weight,
        height: height,
      ).copyWith(fontFeatures: _numbers);
}
