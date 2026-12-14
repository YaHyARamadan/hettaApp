/// Where an order is in its life, from placing it to the end.
enum OrderStatus {
  pending,
  preparing,
  onTheWay,
  delivered,
  cancelled;

  /// The customer can cancel until the order is on its way.
  bool get canCancel =>
      this == OrderStatus.pending || this == OrderStatus.preparing;

  /// True while the order can still be tracked.
  bool get isActive =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;
}
