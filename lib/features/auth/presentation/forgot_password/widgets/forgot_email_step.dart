import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/auth/presentation/auth_validators.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_state.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:material_ui/material_ui.dart';

/// Step one: the account's email, to send the code to.
class ForgotEmailStep extends StatefulWidget {
  const ForgotEmailStep({super.key, required this.state});

  final ForgotPasswordState state;

  @override
  State<ForgotEmailStep> createState() => _ForgotEmailStepState();
}

class _ForgotEmailStepState extends State<ForgotEmailStep> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(
    text: widget.state.email,
  );

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ForgotPasswordCubit>().sendLink(
      Validators.normalizeEmail(_email.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Column(
        children: [
          AuthHeading(
            title: l10n.forgotTitle,
            subtitle: l10n.forgotEmailSubtitle,
          ),
          const SizedBox(height: 24),
          AppTextField(
            label: l10n.emailLabel,
            hint: l10n.emailHint,
            controller: _email,
            prefixIcon: Icons.email_outlined,
            validator: (String? value) => AuthValidators.email(l10n, value),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: l10n.forgotSendLink,
              onPressed: _submit,
              isLoading: widget.state.isBusy,
              trailingIcon: AppIcons.arrowForward,
            ),
          ),
        ],
      ),
    );
  }
}
