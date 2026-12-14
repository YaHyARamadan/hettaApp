import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The page title with its subtitle under it, centered.
class AuthHeading extends StatelessWidget {
  const AuthHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.subtitleSize = 14,
    this.gap = 6,
  });

  final String title;
  final String subtitle;
  final double subtitleSize;

  /// The space between the title and the subtitle.
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: AppTextStyles.display.copyWith(color: AppColors.ink900),
      ),
      SizedBox(height: gap),
      Text(
        subtitle,
        textAlign: TextAlign.center,
        style: AppTextStyles.body.copyWith(
          fontSize: subtitleSize,
          color: AppColors.ink500,
        ),
      ),
    ],
  );
}
