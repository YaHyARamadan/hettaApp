import 'package:hetta/core/theme/app_role_style.dart';
import 'package:material_ui/material_ui.dart';

/// Gives the pages under it one side's look (see [AppRoleStyle]): the
/// headers, tab bars and backgrounds below read it.
class AppRoleScope extends StatelessWidget {
  const AppRoleScope({super.key, required this.look, required this.child});

  final AppRoleLook look;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData base = Theme.of(context);
    final AppRoleStyle style = AppRoleStyle.forLook(look);
    return Theme(
      data: base.copyWith(
        extensions: [...base.extensions.values, style],
        tabBarTheme: base.tabBarTheme.copyWith(
          labelColor: style.tabSelected,
          unselectedLabelColor: style.tabUnselected,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          indicator: BoxDecoration(
            color: style.tabIndicator,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      child: child,
    );
  }
}
