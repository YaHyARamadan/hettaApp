import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';

String loginFailureMessage(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      UnauthorizedFailure() => l10n.invalidCredentials,
      NetworkFailure() => l10n.commonNetworkError,
      _ => l10n.commonServerError,
    };
