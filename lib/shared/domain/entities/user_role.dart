/// What an account may do: customers order, admins run the shop, riders
/// deliver.
enum UserRole {
  customer,
  admin,
  rider,

  /// Customer service: reads and answers reports.
  support;

  static UserRole parse(Object? value) =>
      UserRole.values.asNameMap()['$value'] ?? UserRole.customer;
}
