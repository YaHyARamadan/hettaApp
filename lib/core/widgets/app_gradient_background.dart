import 'package:flutter/services.dart';
import 'package:hetta/core/theme/app_gradients.dart';
import 'package:material_ui/material_ui.dart';

/// The yellow brand gradient behind a screen, with dark status bar icons.
/// Wrap a screen's body in it so the bottom navigation bar shows over it.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: AppGradients.primaryVertical),
      child: SafeArea(bottom: false, child: child),
    ),
  );
}
