import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a main tab (categories, orders, account): the Hetta mark,
/// the tab's title and its actions on one 56 high line. Every tab starts
/// the same way, so the app reads as one brand.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.actions = const [],
  });

  final String title;

  /// Icon buttons on the end side, such as the cart.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Row(
      children: [
        const HettaLogo(height: 26, width: 26),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headline.copyWith(
                fontSize: 20,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ),
        ...actions,
      ],
    ),
  );
}
