import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';

/// The user-facing message for a failure on a content screen.
String failureMessage(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      NetworkFailure() => l10n.commonNetworkError,
      _ => l10n.commonServerError,
    };
