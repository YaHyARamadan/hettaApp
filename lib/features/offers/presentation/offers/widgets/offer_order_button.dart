import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:hetta/shared/presentation/offer_theme_style.dart';
import 'package:material_ui/material_ui.dart';

/// The "Order now" pill, in the colors of the offer's style.
class OfferOrderButton extends StatelessWidget {
  const OfferOrderButton({
    super.key,
    required this.theme,
    required this.onPressed,
  });

  final OfferTheme theme;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final OfferThemeStyle style = OfferThemeStyle.of(theme);
    return FilledButton.icon(
      onPressed: onPressed,
      iconAlignment: IconAlignment.end,
      icon: const Icon(AppIcons.arrowForward, size: 16),
      label: Text(AppLocalizations.of(context).offersOrderNow),
      style: FilledButton.styleFrom(
        backgroundColor: style.buttonBackground,
        foregroundColor: style.buttonForeground,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: const StadiumBorder(),
      ),
    );
  }
}
