/// What an account may do: customers order, admins run the shop, riders
/// deliver.
enum UserRole {
  customer,

  /// The main admin: everything, including accounts and roles.
  admin,

  /// A company admin under the main admin: runs the shop (orders, catalog,
  /// offers, places, promo codes) but not accounts, roles or the log.
  manager,
  rider,

  /// Customer service: reads and answers reports.
  support,

  /// Works at a partner store: its products, offers, promo codes, orders.
  merchant;

  static UserRole parse(Object? value) =>
      UserRole.values.asNameMap()['$value'] ?? UserRole.customer;

  /// Admins and managers open the admin dashboard.
  bool get runsShop => this == admin || this == manager;

  /// Riders and customer service do not shop; they work from their page.
  bool get isFieldStaff => this == rider || this == support;
}
