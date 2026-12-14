import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_animated_title.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a pushed screen: a back arrow, the title in the middle and an
/// optional page action, in a 56 high bar.
/// Goes back when possible and falls back to home on a deep link.
class AppBackHeader extends StatelessWidget {
  const AppBackHeader({super.key, required this.title, this.trailing});

  final String title;

  /// An optional action on the end side, such as "clear cart".
  final Widget? trailing;

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color fg = AppRoleStyle.of(context).headerForeground;
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              onPressed: () => _goBack(context),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: Icon(AppIcons.back, color: fg),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 56),
            child: AppAnimatedTitle(
              title,
              style: AppTextStyles.title.copyWith(
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: trailing ?? const SizedBox(width: 48),
          ),
        ],
      ),
    );
  }
}
