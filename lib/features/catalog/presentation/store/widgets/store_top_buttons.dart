import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_circle_button.dart';
import 'package:material_ui/material_ui.dart';

/// Back and share, floating over the page so they stay in reach while it
/// scrolls. The space between them lets touches through to the page.
class StoreTopButtons extends StatelessWidget {
  const StoreTopButtons({
    super.key,
    required this.onShare,
    required this.shareTooltip,
  });

  final VoidCallback onShare;
  final String shareTooltip;

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          StoreCircleButton(
            icon: AppIcons.back,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => _goBack(context),
          ),
          const Spacer(),
          StoreCircleButton(
            icon: AppIcons.share,
            tooltip: shareTooltip,
            onPressed: onShare,
          ),
        ],
      ),
    ),
  );
}
