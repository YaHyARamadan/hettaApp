import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A small icon and a line of text, for the facts of an order.
class OrderIconLine extends StatelessWidget {
  const OrderIconLine({
    super.key,
    required this.icon,
    required this.text,
    this.muted = false,
  });

  final IconData icon;
  final String text;
  final bool muted;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: AppColors.ink500),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: muted
                ? AppTextStyles.caption.copyWith(color: AppColors.ink500)
                : AppTextStyles.body,
          ),
        ),
      ],
    ),
  );
}
