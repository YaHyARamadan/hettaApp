import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The customer's note on one product ("no onions"), under its name in the
/// cart, the order and the rider's list.
class AppItemNote extends StatelessWidget {
  const AppItemNote({super.key, required this.note});

  final String note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(AppIcons.edit, size: 12, color: AppColors.ink700),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            note,
            style: AppTextStyles.caption.copyWith(
              fontStyle: FontStyle.italic,
              color: AppColors.ink700,
            ),
          ),
        ),
      ],
    ),
  );
}
