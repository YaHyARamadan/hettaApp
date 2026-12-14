import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_field_group.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:material_ui/material_ui.dart';

/// Edits the wallet rules: how much a rider may owe before new orders stop,
/// and how often they may withdraw. Returns the new rules.
class WalletSettingsSheet extends StatefulWidget {
  const WalletSettingsSheet({super.key, required this.current});

  final WalletSettings current;

  static Future<WalletSettings?> show(
    BuildContext context,
    WalletSettings current,
  ) => showModalBottomSheet<WalletSettings>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => WalletSettingsSheet(current: current),
  );

  @override
  State<WalletSettingsSheet> createState() => _WalletSettingsSheetState();
}

class _WalletSettingsSheetState extends State<WalletSettingsSheet> {
  // The limit is typed as the debt, a positive amount: 100 is -100 EGP.
  late final TextEditingController _debt = TextEditingController(
    text: Formatters.egpField(-widget.current.minBalanceInPiasters),
  );
  late final TextEditingController _days = TextEditingController(
    text: '${widget.current.withdrawalDays}',
  );

  @override
  void dispose() {
    _debt.dispose();
    _days.dispose();
    super.dispose();
  }

  void _save() {
    final int? debt = Formatters.parseEgp(_debt.text);
    final double? days = Formatters.parseNumber(_days.text);
    final WalletSettings next = WalletSettings(
      minBalanceInPiasters: -(debt ?? -1),
      withdrawalDays: days == null || days != days.roundToDouble()
          ? -1
          : days.toInt(),
    );
    if (debt == null || !next.isValid) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context).adminWalletInvalid,
      );
      return;
    }
    Navigator.of(context).pop(next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.adminWalletTitle, style: AppTextStyles.headline),
            const SizedBox(height: 4),
            Text(l10n.adminWalletHint, style: AppTextStyles.caption),
            const SizedBox(height: 12),
            AppFieldGroup(
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              fields: [
                (l10n.adminWalletDebtLabel, _debt),
                (l10n.adminWalletDaysLabel, _days),
              ],
            ),
            Text(l10n.adminWalletDaysHint, style: AppTextStyles.caption),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.adminWalletSave,
              trailingIcon: AppIcons.check,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
