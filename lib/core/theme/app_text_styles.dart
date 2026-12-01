import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

/// App typography. Colors are left out on purpose: pass a color from the
/// current theme so text stays readable in every theme.
abstract final class AppTextStyles {
  /// Poppins for Latin text, with Cairo as the Arabic fallback.
  static const String fontFamily = 'Poppins';

  static final String arabicFontFamily =
      GoogleFonts.cairo().fontFamily ?? 'Cairo';

  /// The brand wordmark, set in Poppins Black with Cairo for Arabic glyphs.
  static final TextStyle wordmark = _poppins(
    fontSize: 96,
    fontWeight: FontWeight.w900,
    height: 1,
  );

  static final TextStyle display = _poppins(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static final TextStyle headline = _poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static final TextStyle title = _poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static final TextStyle body = _poppins(fontSize: 14, height: 1.5);
  static final TextStyle caption = _poppins(fontSize: 12, height: 1.4);

  static TextStyle _poppins({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
  }) => GoogleFonts.poppins(
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
  ).copyWith(fontFamilyFallback: [arabicFontFamily]);
}
