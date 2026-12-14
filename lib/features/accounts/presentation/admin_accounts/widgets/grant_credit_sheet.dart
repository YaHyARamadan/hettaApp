import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:material_ui/material_ui.dart';

/// The admin gives an account Hetta credit (cashback) or takes some back
/// (a correction). Returns (piasters, note), negative for a correction.
class GrantCreditSheet extends StatefulWidget {
  const GrantCreditSheet({super.key, required this.account});

  final ManagedAccount account;

  static Future<(int, String)?> show(
    BuildContext context,
    ManagedAccount account,
  ) => showModalBottomSheet<(int, String)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => GrantCreditSheet(account: account),
  );

  @override
  State<GrantCreditSheet> createState() => _GrantCreditSheetState();
}

class _GrantCreditSheetState extends State<GrantCreditSheet> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  bool _takeBack = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _piasters {
    final int? value = Formatters.parseEgp(_amount.text);
    if (value == null || value <= 0) return null;
    return _takeBack ? -value : value;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final int? amount = _piasters;
    final int after = widget.account.creditInPiasters + (amount ?? 0);
    final bool valid =
        amount != null && after >= 0 && _note.text.trim().length >= 3;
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
            Text(l10n.creditGrantTitle, style: AppTextStyles.title),
            Text(
              widget.account.email,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(AppIcons.add),
                  label: Text(l10n.creditGrantAdd),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(AppIcons.reorder),
                  label: Text(l10n.creditGrantTakeBack),
                ),
              ],
              selected: {_takeBack},
              onSelectionChanged: (value) =>
                  setState(() => _takeBack = value.first),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: l10n.creditGrantAmount,
              hint: '50',
              controller: _amount,
              prefixIcon: AppIcons.credit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _note,
              maxLength: 300,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: l10n.creditGrantNote),
            ),
            Text(
              l10n.creditGrantAfter(Formatters.formatPiasters(after, language)),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                color: after < 0 ? AppColors.error : AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: l10n.creditGrantConfirm,
              onPressed: valid
                  ? () => Navigator.of(context).pop((amount, _note.text.trim()))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
