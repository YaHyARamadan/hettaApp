import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:material_ui/material_ui.dart';

/// The empty state for a list: an illustration (or an icon), an optional
/// title, one line saying why it's empty and, when given, an action that
/// tells the user what to do next.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.imageAsset,
    this.actionLabel,
    this.onAction,
  }) : assert(
         icon != null || imageAsset != null,
         'Pass an icon or an illustration.',
       );

  final String message;
  final String? title;
  final IconData? icon;

  /// An illustration from AppIllustrations; wins over [icon].
  final String? imageAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (imageAsset case final String asset)
            Image.asset(asset, height: 160, excludeFromSemantics: true)
          else
            AppIconCircle(
              icon: icon!,
              size: 80,
              backgroundColor: AppColors.surfaceCream,
            ),
          const SizedBox(height: 16),
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                fontWeight: FontWeight.w700,
                color: AppRoleStyle.of(context).contentForeground,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: AppRoleStyle.of(context).contentForeground
                  .withValues(alpha: 0.8),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 24),
            AppButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    ),
  );
}
