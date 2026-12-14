import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/entities/request_draft.dart';

abstract interface class RequestsRepository {
  /// Places the private order as an order; returns the order id.
  Future<Either<Failure, String>> create(RequestDraft draft);

  Future<Either<Failure, List<CustomRequest>>> mine();

  Future<Either<Failure, List<RequestOffer>>> offers(String requestId);

  /// Turns the request into an order with that rider; returns the order id.
  /// [paymentReference] is the transfer's reference when the request is
  /// paid by InstaPay or Vodafone Cash.
  Future<Either<Failure, String>> accept(
    String offerId, {
    String? paymentReference,
  });

  Future<Either<Failure, Unit>> cancel(String requestId);

  /// Riders: open requests.
  Future<Either<Failure, List<CustomRequest>>> open();

  /// Whether this device has shown how "order anything" works.
  bool introSeen();
  Future<void> markIntroSeen();

  /// Riders: send or update a price.
  Future<Either<Failure, Unit>> offer({
    required String requestId,
    required int itemsInPiasters,
    required int extraInPiasters,
    String note = '',
  });
}
