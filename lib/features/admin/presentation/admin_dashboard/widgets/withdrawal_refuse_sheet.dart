import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Why a withdrawal is refused (optional; the rider reads it). Returns the
/// reason, or null when the sheet is closed.
class WithdrawalRefuseSheet extends StatefulWidget {
  const WithdrawalRefuseSheet({super.key, required this.riderName});

  final String riderName;

  static Future<String?> show(BuildContext context, String rider) =>
      showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => WithdrawalRefuseSheet(riderName: rider),
      );

  @override
  State<WithdrawalRefuseSheet> createState() => _WithdrawalRefuseSheetState();
}

class _WithdrawalRefuseSheetState extends State<WithdrawalRefuseSheet> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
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
            l10n.adminWithdrawalRefuseTitle(widget.riderName),
            style: AppTextStyles.title,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.adminWithdrawalNote,
            hint: l10n.adminWithdrawalNoteHint,
            controller: _note,
            prefixIcon: AppIcons.edit,
          ),
          const SizedBox(height: 16),
          AppButton(
            label: l10n.adminWithdrawalRefuse,
            onPressed: () => Navigator.of(context).pop(_note.text.trim()),
          ),
        ],
      ),
    );
  }
}
