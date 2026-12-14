import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

/// The role's name in the app's language.
String roleLabel(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.admin => l10n.roleAdmin,
  UserRole.manager => l10n.roleManager,
  UserRole.rider => l10n.roleRider,
  UserRole.support => l10n.roleSupport,
  UserRole.merchant => l10n.roleMerchant,
  UserRole.customer => l10n.adminRemoveFromTeam,
};
