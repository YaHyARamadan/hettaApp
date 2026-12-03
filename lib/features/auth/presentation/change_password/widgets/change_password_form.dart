import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_cubit.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_state.dart';
import 'package:material_ui/material_ui.dart';

/// The two password fields and the save button of the change password sheet.
class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key, this.onDone});

  /// Called when the password was saved. Without it the sheet closes.
  final VoidCallback? onDone;

  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _problemText(AppLocalizations l10n, ChangePasswordState state) =>
      switch (state.problem) {
        PasswordProblem.tooShort => l10n.passwordTooShort,
        PasswordProblem.mismatch => l10n.passwordMismatch,
        null =>
          state.failure == null ? null : failureMessage(l10n, state.failure!),
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listenWhen: (a, b) => b.done,
      listener: (context, state) => widget.onDone != null
          ? widget.onDone!()
          : Navigator.of(context).pop(true),
      builder: (context, state) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: l10n.newPasswordLabel,
              hint: l10n.passwordHint,
              controller: _password,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: l10n.confirmPasswordLabel,
              hint: l10n.passwordHint,
              controller: _confirm,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
            ),
            if (_problemText(l10n, state) case final String message) ...[
              const SizedBox(height: 8),
              Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: l10n.profileSaveChanges,
              isLoading: state.isSaving,
              onPressed: () => context.read<ChangePasswordCubit>().submit(
                _password.text,
                _confirm.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
