import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// "Add to cart • EGP 120", pinned at the bottom.
class AddToCartBar extends StatelessWidget {
  const AddToCartBar({
    super.key,
    required this.totalInPiasters,
    required this.onPressed,
  });

  final int totalInPiasters;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return AppBottomActionBar(
      child: AppButton(
        label:
            '${AppLocalizations.of(context).productAddToCart} • '
            '${Formatters.formatPiasters(totalInPiasters, lang)}',
        trailingIcon: AppIcons.cart,
        onPressed: onPressed,
      ),
    );
  }
}
