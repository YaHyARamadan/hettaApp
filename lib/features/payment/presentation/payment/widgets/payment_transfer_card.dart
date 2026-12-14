import 'package:flutter/services.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:material_ui/material_ui.dart';

/// For InstaPay and Vodafone Cash: where to send the total (with a copy
/// button) and the field for the transfer details the order needs.
class PaymentTransferCard extends StatelessWidget {
  const PaymentTransferCard({
    super.key,
    required this.method,
    required this.reference,
    required this.onReferenceChanged,
  });

  final PaymentMethod method;
  final String reference;
  final ValueChanged<String> onReferenceChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasAccount = method.account.isNotEmpty;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasAccount)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.paymentTransferTo,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.ink500,
                        ),
                      ),
                      SelectableText(
                        method.account,
                        style: AppTextStyles.title.copyWith(
                          color: AppColors.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.paymentAccountCopied,
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: method.account),
                    );
                    if (context.mounted) {
                      AppSnackBar.success(context, l10n.paymentAccountCopied);
                    }
                  },
                  icon: const Icon(AppIcons.copy),
                ),
              ],
            )
          else
            Text(
              l10n.paymentTransferNoAccount,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink700),
            ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.paymentReferenceLabel,
            hint: l10n.paymentReferenceHint,
            prefixIcon: AppIcons.vodafoneCash,
            keyboardType: TextInputType.text,
            onChanged: onReferenceChanged,
          ),
        ],
      ),
    );
  }
}
