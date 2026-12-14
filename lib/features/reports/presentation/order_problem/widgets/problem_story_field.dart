import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The customer's own words about what went wrong.
class ProblemStoryField extends StatelessWidget {
  const ProblemStoryField({
    super.key,
    required this.controller,
    required this.hint,
  });

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    minLines: 3,
    maxLines: 8,
    maxLength: 1500,
    textInputAction: TextInputAction.newline,
    style: AppTextStyles.body.copyWith(color: AppColors.onSurface),
    decoration: InputDecoration(hintText: hint, counterText: ''),
  );
}
