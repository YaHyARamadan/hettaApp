import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the owner account of a partner store. The owner then manages the
/// store's products, prices, offers, codes and staff.
class StoreOwnerSheet extends StatefulWidget {
  const StoreOwnerSheet({super.key, required this.storeId});

  final String storeId;

  static Future<void> show(BuildContext context, {required String storeId}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => StoreOwnerSheet(storeId: storeId),
      );

  @override
  State<StoreOwnerSheet> createState() => _StoreOwnerSheetState();
}

class _StoreOwnerSheetState extends State<StoreOwnerSheet> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _create() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await AdminService().createStoreOwner(
        widget.storeId,
        NewStaffAccount(
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
          password: _password.text,
        ),
      );
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.adminAccountCreated);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      final Failure failure = toFailure(error);
      AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.adminCreateInvalid
            : failure.message.contains('already')
            ? l10n.adminEmailTaken
            : failureMessage(l10n, failure),
      );
    }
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
            Text(l10n.storeCreateOwner, style: AppTextStyles.title),
            AppTextField(
              label: l10n.fullNameLabel,
              hint: l10n.fullNameHint,
              controller: _name,
            ),
            AppTextField(
              label: l10n.emailLabel,
              hint: l10n.emailHint,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            AppTextField(
              label: l10n.adminPhone,
              hint: '01xxxxxxxxx',
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            AppTextField(
              label: l10n.adminFirstPassword,
              hint: l10n.passwordHint,
              controller: _password,
              obscureText: true,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: l10n.adminCreateAccount,
              isLoading: _saving,
              onPressed: _create,
            ),
          ],
        ),
      ),
    );
  }
}
