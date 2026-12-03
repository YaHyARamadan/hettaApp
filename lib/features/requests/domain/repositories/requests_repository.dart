import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

abstract interface class RequestsRepository {
  Future<Either<Failure, Unit>> create({
    required String description,
    required PickupPoint pickup,
    required String addressId,
    String? placeId,
  });

  Future<Either<Failure, List<CustomRequest>>> mine();

  Future<Either<Failure, List<RequestOffer>>> offers(String requestId);

  /// Turns the request into an order with that rider; returns the order id.
  Future<Either<Failure, String>> accept(String offerId);

  Future<Either<Failure, Unit>> cancel(String requestId);

  /// Riders: open requests.
  Future<Either<Failure, List<CustomRequest>>> open();

  /// Riders: send or update a price.
  Future<Either<Failure, Unit>> offer({
    required String requestId,
    required int itemsInPiasters,
    required int deliveryInPiasters,
    String note = '',
  });
}
