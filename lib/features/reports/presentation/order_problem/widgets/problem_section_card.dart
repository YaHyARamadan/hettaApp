import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// A card of the problem page: a title, a line under it, then its content.
class ProblemSectionCard extends StatelessWidget {
  const ProblemSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AppTextStyles.title.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        if (subtitle case final String line) ...[
          const SizedBox(height: 2),
          Text(
            line,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
          ),
        ],
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}
