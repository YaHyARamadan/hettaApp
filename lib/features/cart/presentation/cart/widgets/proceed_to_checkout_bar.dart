import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

class ProceedToCheckoutBar extends StatelessWidget {
  const ProceedToCheckoutBar({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppBottomActionBar(
    child: AppButton(
      label: AppLocalizations.of(context).cartCheckout,
      trailingIcon: AppIcons.arrowForward,
      onPressed: onPressed,
    ),
  );
}
