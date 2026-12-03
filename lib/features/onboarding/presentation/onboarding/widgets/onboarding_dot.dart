import 'package:material_ui/material_ui.dart';

const double _dotSize = 8;

class OnboardingDot extends StatelessWidget {
  const OnboardingDot({super.key, required this.color, this.width = _dotSize});

  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: _dotSize,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(_dotSize / 2),
      ),
    );
  }
}
