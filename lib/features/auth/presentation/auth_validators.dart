import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/utils/validators.dart';

/// The form validators of the auth pages, with their localized messages.
abstract final class AuthValidators {
  static String? email(AppLocalizations l10n, String? value) =>
      switch (Validators.validateEmail(value ?? '')) {
        null => null,
        ValidationError.requiredField => l10n.emailRequired,
        _ => l10n.emailInvalid,
      };

  static String? password(AppLocalizations l10n, String? value) =>
      Validators.validateRequired(value ?? '') == null
      ? null
      : l10n.passwordRequired;

  static String? name(AppLocalizations l10n, String? value) =>
      value == null || value.trim().isEmpty ? l10n.nameRequired : null;

  static String? confirmPassword(
    AppLocalizations l10n,
    String? value,
    String password,
  ) {
    if (value == null || value.isEmpty) return l10n.confirmPasswordRequired;
    return value == password ? null : l10n.passwordMismatch;
  }
}
