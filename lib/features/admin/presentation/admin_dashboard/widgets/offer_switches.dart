import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The offer's "featured" and "active" switches.
class OfferSwitches extends StatelessWidget {
  const OfferSwitches({
    super.key,
    required this.featured,
    required this.active,
    required this.onFeatured,
    required this.onActive,
  });

  final bool featured;
  final bool active;
  final ValueChanged<bool> onFeatured;
  final ValueChanged<bool> onActive;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.adminOfferFeatured),
          subtitle: Text(l10n.adminOfferFeaturedHint),
          value: featured,
          onChanged: onFeatured,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.adminOfferActive),
          value: active,
          onChanged: onActive,
        ),
      ],
    );
  }
}
