import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// The pinned "Confirm payment" CTA in the thumb zone, above the nav bar.
class ConfirmPaymentBar extends StatelessWidget {
  const ConfirmPaymentBar({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    child: AppButton(
      label: AppLocalizations.of(context).paymentConfirm,
      trailingIcon: AppIcons.arrowForward,
      isLoading: isLoading,
      onPressed: onPressed,
    ),
  );
}
