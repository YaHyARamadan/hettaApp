import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:material_ui/material_ui.dart';

/// A loading placeholder with a light sweep moving in the reading direction
/// (right to left in Arabic). Every box starts its sweep from the same
/// clock, so all the boxes on a screen shine together as one surface.
/// Holds still when the system asks for reduced motion.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.width, this.height, this.borderRadius});

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  static const Duration period = Duration(milliseconds: 1300);

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SkeletonBox.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      final int ms = SkeletonBox.period.inMilliseconds;
      _controller
        ..value = DateTime.now().millisecondsSinceEpoch % ms / ms
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // The light band travels from -1 to 2 widths across the box.
        final double t = _controller.value * 3 - 1;
        final double at = rtl ? 1 - t : t;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? AppRadii.cardAll,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [AppColors.ink100, Color(0xFFF8F8FA), AppColors.ink100],
              stops: [
                (at - 0.3).clamp(0.0, 1.0),
                at.clamp(0.0, 1.0),
                (at + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}
