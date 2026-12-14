import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_team_cubit.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a new rider (or admin) account: name, email, phone and a first
/// password the admin hands over.
class CreateStaffSheet extends StatefulWidget {
  const CreateStaffSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<AdminTeamCubit>(),
      child: const CreateStaffSheet(),
    ),
  );

  @override
  State<CreateStaffSheet> createState() => _CreateStaffSheetState();
}

class _CreateStaffSheetState extends State<CreateStaffSheet> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  UserRole _role = UserRole.rider;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  String _message(AppLocalizations l10n, Failure failure) => switch (failure) {
    ValidationFailure() => l10n.adminCreateInvalid,
    ServerFailure(:final message) when message.contains('already') =>
      l10n.adminEmailTaken,
    _ => failureMessage(l10n, failure),
  };

  Future<void> _create() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final Failure? failure = await context.read<AdminTeamCubit>().create(
      NewStaffAccount(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
        role: _role,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.adminAccountCreated);
    } else {
      AppSnackBar.error(context, _message(l10n, failure));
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
            Text(l10n.adminCreateAccount, style: AppTextStyles.title),
            const SizedBox(height: 12),
            SegmentedButton<UserRole>(
              segments: [
                ButtonSegment(
                  value: UserRole.rider,
                  label: Text(l10n.roleRider),
                ),
                ButtonSegment(
                  value: UserRole.support,
                  label: Text(l10n.roleSupport),
                ),
                ButtonSegment(
                  value: UserRole.manager,
                  label: Text(l10n.roleManager),
                ),
                ButtonSegment(
                  value: UserRole.admin,
                  label: Text(l10n.roleAdmin),
                ),
              ],
              selected: {_role},
              onSelectionChanged: (value) =>
                  setState(() => _role = value.first),
            ),
            const SizedBox(height: 8),
            AppTextField(
              label: l10n.fullNameLabel,
              hint: l10n.fullNameHint,
              controller: _name,
              prefixIcon: Icons.person_outline,
            ),
            AppTextField(
              label: l10n.emailLabel,
              hint: l10n.emailHint,
              controller: _email,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              enableSuggestions: false,
            ),
            AppTextField(
              label: l10n.adminPhone,
              hint: '01xxxxxxxxx',
              controller: _phone,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            AppTextField(
              label: l10n.adminFirstPassword,
              hint: l10n.passwordHint,
              controller: _password,
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
            ),
            const SizedBox(height: 16),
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
