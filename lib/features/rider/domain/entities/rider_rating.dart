import 'package:equatable/equatable.dart';

/// A rating the rider got from a customer ([received]) or gave one.
final class RiderRating extends Equatable {
  const RiderRating({
    required this.received,
    required this.orderId,
    required this.stars,
    required this.otherName,
    required this.ratedAt,
  });

  final bool received;
  final String orderId;

  /// 1 to 5.
  final int stars;

  /// The customer's name.
  final String otherName;
  final DateTime ratedAt;

  @override
  List<Object?> get props => [received, orderId, stars, otherName, ratedAt];
}
