import 'package:equatable/equatable.dart';

/// One line of an order as the rider reads it before buying it.
final class StaffOrderItem extends Equatable {
  const StaffOrderItem({
    required this.name,
    required this.quantity,
    this.size = '',
    this.addOns = '',
    this.unitInPiasters = 0,
    this.note = '',
  });

  final String name;
  final int quantity;
  final String size;
  final String addOns;
  final int unitInPiasters;

  /// What the customer asked for this product ("no onions").
  final String note;

  /// "Large · Cheese, Sauce", or empty.
  String get extras => [size, addOns].where((s) => s.isNotEmpty).join(' · ');

  @override
  List<Object?> get props => [
    name,
    quantity,
    size,
    addOns,
    unitInPiasters,
    note,
  ];
}
