import 'package:flutter/services.dart';
import 'package:hetta/core/theme/app_gradients.dart';
import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:material_ui/material_ui.dart';

const String _skylinePattern =
    'assets/images/onboarding/Alexandria_patterns.webp';

/// The yellow brand gradient behind a screen, with dark status bar icons and
/// the faint Alexandria skyline at the bottom, behind all the content.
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
      child: Stack(
        children: [
          const Positioned.fill(child: AppAmbientMotion()),
          const PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 0.14,
                  child: Image(
                    image: AssetImage(_skylinePattern),
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(bottom: false, child: child),
        ],
      ),
    ),
  );
}
