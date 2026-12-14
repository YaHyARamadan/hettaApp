import 'package:equatable/equatable.dart';

/// A rider's record: how customers rate them and how much they delivered.
final class RiderStats extends Equatable {
  const RiderStats({
    this.averageRating = 0,
    this.ratings = 0,
    this.delivered = 0,
    this.deliveredToday = 0,
  });

  /// Out of 5; 0 until someone rates them.
  final double averageRating;

  /// How many customers rated them.
  final int ratings;
  final int delivered;
  final int deliveredToday;

  @override
  List<Object?> get props => [
    averageRating,
    ratings,
    delivered,
    deliveredToday,
  ];
}
