/// Where an order is in its life, from placing it to the end.
enum OrderStatus {
  pending,
  preparing,
  onTheWay,
  delivered,
  cancelled;

  /// The step of the tracking timeline this status falls on: preparing,
  /// on the way, delivered.
  int get trackingStep => switch (this) {
    OrderStatus.pending || OrderStatus.preparing || OrderStatus.cancelled => 0,
    OrderStatus.onTheWay => 1,
    OrderStatus.delivered => 2,
  };

  /// The customer can cancel until the order is on its way.
  bool get canCancel =>
      this == OrderStatus.pending || this == OrderStatus.preparing;

  /// True while the order can still be tracked.
  bool get isActive =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;
}
