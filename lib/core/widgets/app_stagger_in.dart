import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a list item fade and rise into place, a little after the one before
/// it, so a list arrives as a gentle cascade. Off under reduced motion.
class AppStaggerIn extends StatelessWidget {
  const AppStaggerIn({super.key, required this.index, required this.child});

  /// The item's position; later items start later (capped, so long lists
  /// never wait).
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return child
        .animate(delay: Duration(milliseconds: 60 * index.clamp(0, 8)))
        .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
        .slideY(
          begin: 0.18,
          end: 0,
          duration: 320.ms,
          curve: Curves.easeOutCubic,
        );
  }
}
