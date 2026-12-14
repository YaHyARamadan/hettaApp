import 'package:hetta/core/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Shared-axis page change: the new page slides in a little from the
/// reading direction while fading in, and the old page drifts the other
/// way while fading out. Calm and quick, like the big delivery apps.
class AppSharedAxisTransitionsBuilder extends PageTransitionsBuilder {
  const AppSharedAxisTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.long;

  @override
  Duration get reverseTransitionDuration => AppMotion.medium;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final double dir = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final Animation<double> inCurve = CurvedAnimation(
      parent: animation,
      curve: AppMotion.emphasized,
      reverseCurve: AppMotion.exit,
    );
    final Animation<double> outCurve = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.emphasized,
    );
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.6).animate(outCurve),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: Offset(-0.08 * dir, 0),
        ).animate(outCurve),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0.15, 1, curve: Curves.easeOut),
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.12 * dir, 0),
              end: Offset.zero,
            ).animate(inCurve),
            child: child,
          ),
        ),
      ),
    );
  }
}
