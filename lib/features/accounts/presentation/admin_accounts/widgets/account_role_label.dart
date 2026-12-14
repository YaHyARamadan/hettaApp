import 'package:hetta/core/l10n/app_localizations.dart';

/// An account's role in the app's language.
String accountRoleLabel(AppLocalizations l10n, String role) => switch (role) {
  'admin' => l10n.roleAdmin,
  'manager' => l10n.roleManager,
  'rider' => l10n.roleRider,
  'support' => l10n.roleSupport,
  'merchant' => l10n.roleMerchant,
  _ => l10n.roleCustomer,
};
