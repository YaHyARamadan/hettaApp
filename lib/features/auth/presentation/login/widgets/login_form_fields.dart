import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/auth/presentation/auth_validators.dart';
import 'package:material_ui/material_ui.dart';

/// The email and password fields, with "Forgot password?" under them.
class LoginFormFields extends StatelessWidget {
  const LoginFormFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.onSubmit,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AppTextField(
          label: l10n.emailLabel,
          hint: l10n.emailHint,
          controller: emailController,
          prefixIcon: Icons.email_outlined,
          validator: (String? value) => AuthValidators.email(l10n, value),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: l10n.passwordLabel,
          hint: l10n.passwordHint,
          controller: passwordController,
          prefixIcon: Icons.lock_outline,
          validator: (String? value) => AuthValidators.password(l10n, value),
          textInputAction: TextInputAction.done,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          autocorrect: false,
          enableSuggestions: false,
          onFieldSubmitted: (_) => onSubmit(),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => context.pushNamed(RouteNames.forgotPassword),
            child: Text(l10n.forgotLink),
          ),
        ),
      ],
    );
  }
}
