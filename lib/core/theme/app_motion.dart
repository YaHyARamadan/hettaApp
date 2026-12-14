import 'package:flutter/animation.dart';

/// The one motion language of the app: three durations and two curves.
abstract final class AppMotion {
  /// Taps, toggles, small state changes.
  static const Duration short = Duration(milliseconds: 150);

  /// Most transitions: cards, sheets, content swaps.
  static const Duration medium = Duration(milliseconds: 260);

  /// Page changes and hero moments.
  static const Duration long = Duration(milliseconds: 420);

  /// Gap between list items entering one after another.
  static const Duration stagger = Duration(milliseconds: 45);

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve exit = Cubic(0.3, 0, 1, 1);
}
