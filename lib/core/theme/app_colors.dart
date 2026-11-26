import 'package:flutter/painting.dart';

/// Brand palette. Every value is a placeholder: replace it with the final
/// brand color.
abstract final class AppColors {
  static const Color primary = Color(0xFFFFC107); // brand yellow
  static const Color onPrimary = Color(0xFF111111);
  static const Color secondary = Color(0xFF111111); // brand black
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFD32F2F);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF111111);
}
