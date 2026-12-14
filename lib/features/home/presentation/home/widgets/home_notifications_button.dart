import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The bell, with a dot while there are unread notifications.
class HomeNotificationsButton extends StatelessWidget {
  const HomeNotificationsButton({super.key, required this.unread});

  final bool unread;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.homeNotificationsLabel,
      child: InkWell(
        onTap: () => context.pushNamed(RouteNames.notifications),
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(AppIcons.notification, size: 26),
            ),
            if (unread)
              PositionedDirectional(
                top: 1,
                end: 1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
