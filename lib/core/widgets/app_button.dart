import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The shared black pill button used by onboarding and authentication.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => AppPressable(
    enabled: onPressed != null && !isLoading,
    child: FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.onPrimary,
        foregroundColor: AppColors.onSecondary,
        disabledBackgroundColor: AppColors.onPrimary.withValues(alpha: 0.72),
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.title.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primary,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 16),
                  Icon(trailingIcon, color: AppColors.primary),
                ],
              ],
            ),
    ),
  );
}
