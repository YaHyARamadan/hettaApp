import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';

String loginFailureMessage(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      UnauthorizedFailure(:final String message)
          when message == accountBlockedMessage ||
              message.toLowerCase().contains('banned') =>
        l10n.accountBlocked,
      UnauthorizedFailure() => l10n.invalidCredentials,
      NetworkFailure() => l10n.commonNetworkError,
      _ => l10n.commonServerError,
    };

/// Supabase refuses a password login until the sign-up code is entered
/// ("Confirm email" on). The login sends such an account to the code page.
bool isEmailNotConfirmed(Failure failure) =>
    failure is UnauthorizedFailure &&
    failure.message.toLowerCase().contains('not confirmed');
