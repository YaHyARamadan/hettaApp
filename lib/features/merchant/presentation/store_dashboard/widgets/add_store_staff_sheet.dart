import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_team_cubit.dart';
import 'package:material_ui/material_ui.dart';

class AddStoreStaffSheet extends StatefulWidget {
  const AddStoreStaffSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<StoreTeamCubit>(),
      child: const AddStoreStaffSheet(),
    ),
  );

  @override
  State<AddStoreStaffSheet> createState() => _AddStoreStaffSheetState();
}

class _AddStoreStaffSheetState extends State<AddStoreStaffSheet> {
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

  Future<void> _add() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final Failure? failure = await context.read<StoreTeamCubit>().add(
      NewStaffAccount(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.adminAccountCreated);
    } else {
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
              onPressed: _add,
            ),
          ],
        ),
      ),
    );
  }
}
