import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_cubit.dart';
import 'package:hetta/features/auth/presentation/change_password/widgets/change_password_form.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Where the password reset link lands: choose the new password, then the
/// router takes the user home.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocProvider<ChangePasswordCubit>(
      create: (_) => ChangePasswordCubit(),
      child: AuthScaffold(
        child: Column(
          children: [
            const SizedBox(height: 24),
            AuthHeading(
              title: l10n.resetNewTitle,
              subtitle: l10n.resetNewSubtitle,
            ),
            const SizedBox(height: 24),
            ChangePasswordForm(onDone: AppServices.session.finishRecovery),
          ],
        ),
      ),
    );
  }
}
