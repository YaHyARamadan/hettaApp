import 'package:flutter/painting.dart';

/// Corner radii: chips, cards, sheets and pills. Nothing else is used.
abstract final class AppRadii {
  static const double chip = 8;
  static const double card = 12;
  static const double sheet = 20;

  static const BorderRadius chipAll = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}
