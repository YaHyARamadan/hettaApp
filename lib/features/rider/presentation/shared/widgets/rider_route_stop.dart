import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class RiderRouteStop extends StatelessWidget {
  const RiderRouteStop({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: AppColors.ink900),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: AppTextStyles.body)),
    ],
  );
}
