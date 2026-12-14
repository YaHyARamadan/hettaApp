import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Money a rider handed in: the amount and a note. Returns them, or null.
class SettlementSheet extends StatefulWidget {
  const SettlementSheet({super.key, required this.riderName});

  final String riderName;

  static Future<(int, String)?> show(BuildContext context, String rider) =>
      showModalBottomSheet<(int, String)>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => SettlementSheet(riderName: rider),
      );

  @override
  State<SettlementSheet> createState() => _SettlementSheetState();
}

class _SettlementSheetState extends State<SettlementSheet> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final int? amount = Formatters.parseEgp(_amount.text);
    if (amount == null || amount <= 0) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context).riderPaymentInvalid,
      );
      return;
    }
    Navigator.of(context).pop((amount, _note.text.trim()));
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminFinanceSettleTitle(widget.riderName),
            style: AppTextStyles.title,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.riderPaymentAmount,
            hint: '0',
            controller: _amount,
            prefixIcon: AppIcons.cash,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.adminFinanceSettleNote,
            hint: '',
            controller: _note,
            prefixIcon: AppIcons.edit,
          ),
          const SizedBox(height: 16),
          AppButton(
            label: l10n.adminFinanceSettle,
            trailingIcon: AppIcons.check,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
