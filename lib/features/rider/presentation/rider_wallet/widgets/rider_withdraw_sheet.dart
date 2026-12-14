import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:material_ui/material_ui.dart';

/// The rider types how much of their balance to withdraw (all of it to
/// start with). Returns the amount in piasters, or null.
class RiderWithdrawSheet extends StatefulWidget {
  const RiderWithdrawSheet({super.key, required this.wallet});

  final RiderWallet wallet;

  static Future<int?> show(BuildContext context, RiderWallet wallet) =>
      showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => RiderWithdrawSheet(wallet: wallet),
      );

  @override
  State<RiderWithdrawSheet> createState() => _RiderWithdrawSheetState();
}

class _RiderWithdrawSheetState extends State<RiderWithdrawSheet> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _amount = TextEditingController(
    text: Formatters.egpField(widget.wallet.balanceInPiasters),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  bool _fits(int? piasters) =>
      piasters != null &&
      piasters >= RiderWallet.minWithdrawalInPiasters &&
      piasters <= widget.wallet.balanceInPiasters;

  void _send() {
    if (!(_form.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(Formatters.parseEgp(_amount.text));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String balance = Formatters.formatPiasters(
      widget.wallet.balanceInPiasters,
      lang,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.walletWithdrawTitle, style: AppTextStyles.headline),
            const SizedBox(height: 4),
            Text(
              l10n.walletWithdrawHint(balance),
              style: AppTextStyles.body.copyWith(color: AppColors.ink700),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: l10n.walletWithdrawAmount,
              hint: '',
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (text) => _fits(Formatters.parseEgp(text ?? ''))
                  ? null
                  : l10n.walletWithdrawInvalid,
              onFieldSubmitted: (_) => _send(),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.walletWithdrawSend,
              trailingIcon: AppIcons.check,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
