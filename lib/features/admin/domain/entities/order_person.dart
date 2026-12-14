import 'package:equatable/equatable.dart';

/// The customer or the rider of an order, as the admin calls them.
final class OrderPerson extends Equatable {
  const OrderPerson({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.averageRating,
    this.ratings = 0,
  });

  final String id;
  final String name;
  final String phone;
  final String email;

  /// Riders only: the average of their customers' stars, and how many.
  final double? averageRating;
  final int ratings;

  @override
  List<Object?> get props => [id, name, phone, email, averageRating, ratings];
}
