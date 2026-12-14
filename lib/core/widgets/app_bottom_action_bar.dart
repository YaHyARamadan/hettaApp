import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_shadows.dart';
import 'package:material_ui/material_ui.dart';

/// Pins a screen's main action to the bottom, in the thumb zone and above
/// the system gesture area.
class AppBottomActionBar extends StatelessWidget {
  const AppBottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.line)),
      boxShadow: AppShadows.lifted,
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: child,
      ),
    ),
  );
}
