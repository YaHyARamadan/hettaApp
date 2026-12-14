import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_action_button.dart';
import 'package:material_ui/material_ui.dart';

/// See the location, call and share, side by side. Call shows only when the
/// place has a phone number.
class StoreActionsRow extends StatelessWidget {
  const StoreActionsRow({
    super.key,
    required this.onLocation,
    required this.onCall,
    required this.onShare,
  });

  final VoidCallback onLocation;
  final VoidCallback? onCall;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Widget> buttons = [
      StoreActionButton(
        icon: AppIcons.route,
        label: l10n.storeSeeLocation,
        onTap: onLocation,
      ),
      if (onCall case final VoidCallback call)
        StoreActionButton(
          icon: AppIcons.call,
          label: l10n.storeCall,
          onTap: call,
        ),
      StoreActionButton(
        icon: AppIcons.share,
        label: l10n.storeShare,
        onTap: onShare,
      ),
    ];
    return Row(
      children: [
        for (final (int i, Widget button) in buttons.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: button),
        ],
      ],
    );
  }
}
