import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// An editable row: icon, a small label and the text field under it.
class ProfileFieldTile extends StatelessWidget {
  const ProfileFieldTile({
    super.key,
    required this.icon,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
  });

  final IconData icon;
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: AppColors.onSurface.withValues(alpha: 0.1)),
      ),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.onSurface),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              errorText: errorText,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    ),
  );
}
