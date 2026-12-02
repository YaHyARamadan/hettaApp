import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/auth/presentation/auth_validators.dart';
import 'package:material_ui/material_ui.dart';

/// Name, email, password and its confirmation.
class SignupFormFields extends StatelessWidget {
  const SignupFormFields({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmController,
    required this.onSubmit,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AppTextField(
          label: l10n.fullNameLabel,
          hint: l10n.fullNameHint,
          controller: nameController,
          prefixIcon: Icons.person_outline,
          validator: (String? value) => AuthValidators.name(l10n, value),
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
        ),
        const SizedBox(height: 10),
        AppTextField(
          label: l10n.emailLabel,
          hint: l10n.emailHint,
          controller: emailController,
          prefixIcon: Icons.email_outlined,
          validator: (String? value) => AuthValidators.email(l10n, value),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
        ),
        const SizedBox(height: 10),
        AppTextField(
          label: l10n.passwordLabel,
          hint: l10n.passwordHint,
          controller: passwordController,
          prefixIcon: Icons.lock_outline,
          validator: (String? value) => AuthValidators.password(l10n, value),
          textInputAction: TextInputAction.next,
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          autocorrect: false,
          enableSuggestions: false,
        ),
        const SizedBox(height: 10),
        AppTextField(
          label: l10n.confirmPasswordLabel,
          hint: l10n.confirmPasswordHint,
          controller: confirmController,
          prefixIcon: Icons.lock_outline,
          validator: (String? value) => AuthValidators.confirmPassword(
            l10n,
            value,
            passwordController.text,
          ),
          textInputAction: TextInputAction.done,
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          autocorrect: false,
          enableSuggestions: false,
          onFieldSubmitted: (_) => onSubmit(),
        ),
      ],
    );
  }
}
