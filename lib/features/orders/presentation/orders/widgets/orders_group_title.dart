import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// "In progress" / "Earlier orders" above a group of order cards.
class OrdersGroupTitle extends StatelessWidget {
  const OrdersGroupTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, top: 8, bottom: 8),
    child: Text(
      title,
      style: AppTextStyles.caption.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.ink500,
      ),
    ),
  );
}
