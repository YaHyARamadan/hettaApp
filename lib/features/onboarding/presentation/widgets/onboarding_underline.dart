import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The short rounded bar in [AppColors.accent] under an onboarding title.
class OnboardingUnderline extends StatelessWidget {
  const OnboardingUnderline({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 120,
      height: 18,
      child: CustomPaint(painter: _CurvedUnderlinePainter()),
    );
  }
}

class _CurvedUnderlinePainter extends CustomPainter {
  const _CurvedUnderlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Path path = Path()
      ..moveTo(3, size.height * 0.72)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.38,
        size.width * 0.70,
        size.height * 0.18,
        size.width - 3,
        size.height * 0.46,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvedUnderlinePainter oldDelegate) => false;
}
