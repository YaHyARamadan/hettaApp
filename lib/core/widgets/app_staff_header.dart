import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_animated_title.dart';
import 'package:hetta/core/widgets/hetta_brand_mark.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a page a rider or customer service starts on: the HETTA mark,
/// the title, and the way to their notifications and account settings.
class AppStaffHeader extends StatelessWidget {
  const AppStaffHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color fg = AppRoleStyle.of(context).headerForeground;
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          const SizedBox(width: 12),
          const HettaBrandMark(size: 34),
          const SizedBox(width: 8),
          Expanded(
            child: AppAnimatedTitle(
              title,
              textAlign: TextAlign.start,
              style: AppTextStyles.title.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.profileNotifications,
            onPressed: () => context.pushNamed(RouteNames.notifications),
            icon: Icon(AppIcons.notification, color: fg),
          ),
          IconButton(
            tooltip: l10n.accountSettings,
            onPressed: () => context.pushNamed(RouteNames.account),
            icon: Icon(AppIcons.settings, color: fg),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
