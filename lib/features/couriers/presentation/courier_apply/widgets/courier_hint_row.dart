import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:material_ui/material_ui.dart';

/// One thing to know before applying: an icon, a short title and a line.
class CourierHintRow extends StatelessWidget {
  const CourierHintRow({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconCircle(icon: icon, size: 40, iconSize: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
