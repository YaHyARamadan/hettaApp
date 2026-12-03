import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Before taking an order the rider may add an extra fee (EGP). Returns
/// the fee in piasters (0 for none), or null when they changed their mind.
class AcceptOrderSheet extends StatefulWidget {
  const AcceptOrderSheet({super.key});

  static Future<int?> show(BuildContext context) => showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const AcceptOrderSheet(),
  );

  @override
  State<AcceptOrderSheet> createState() => _AcceptOrderSheetState();
}

class _AcceptOrderSheetState extends State<AcceptOrderSheet> {
  final TextEditingController _fee = TextEditingController();

  @override
  void dispose() {
    _fee.dispose();
    super.dispose();
  }

  int get _piasters {
    final double? egp = double.tryParse(_fee.text.trim().replaceAll(',', '.'));
    return egp == null || egp <= 0 ? 0 : (egp * 100).round();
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
          Text(l10n.riderAcceptTitle, style: AppTextStyles.title),
          const SizedBox(height: 4),
          Text(l10n.riderExtraFeeHint, style: AppTextStyles.caption),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.riderExtraFee,
            hint: '0',
            controller: _fee,
            prefixIcon: Icons.payments_outlined,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: l10n.riderClaim,
            onPressed: () => Navigator.of(context).pop(_piasters),
          ),
        ],
      ),
    );
  }
}
