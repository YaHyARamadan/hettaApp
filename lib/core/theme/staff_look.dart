import 'package:hetta/core/theme/app_role_style.dart';

/// The look of the pages customer service shares with customers (reports):
/// staff get the support look, customers keep the yellow one.
abstract final class StaffLook {
  static AppRoleLook of(String? role) => switch (role) {
    'support' || 'admin' || 'manager' => AppRoleLook.support,
    'rider' => AppRoleLook.rider,
    _ => AppRoleLook.customer,
  };
}
