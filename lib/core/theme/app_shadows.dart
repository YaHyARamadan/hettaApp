import 'package:flutter/painting.dart';

/// One soft, tinted elevation for cards and one lifted one for bars and
/// floating buttons. Never harsh black shadows.
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0A101828), blurRadius: 6, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> lifted = [
    BoxShadow(color: Color(0x14101828), blurRadius: 16, offset: Offset(0, 6)),
  ];
}
