import 'package:material_ui/material_ui.dart';

/// The page's mascot illustration, full width at a fixed height.
class AuthMascot extends StatelessWidget {
  const AuthMascot({
    super.key,
    required this.asset,
    this.height = 205,
    this.alignment = Alignment.bottomCenter,
  });

  final String asset;
  final double height;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Image.asset(
      asset,
      fit: BoxFit.contain,
      alignment: alignment,
      excludeFromSemantics: true,
    ),
  );
}
