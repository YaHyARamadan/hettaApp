import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/repositories/requests_repository.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

class CreateRequestUseCase {
  const CreateRequestUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, Unit>> call({
    required String description,
    required PickupPoint? pickup,
    required String? addressId,
    String? placeId,
  }) {
    if (description.trim().length < 3 || pickup == null || addressId == null) {
      return Future.value(
        const Left(ValidationFailure('Describe it, pick a place and address.')),
      );
    }
    return _repository.create(
      description: description.trim(),
      pickup: pickup,
      addressId: addressId,
      placeId: placeId,
    );
  }
}

class GetMyRequestsUseCase {
  const GetMyRequestsUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, List<CustomRequest>>> call() => _repository.mine();
}

class GetOffersUseCase {
  const GetOffersUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, List<RequestOffer>>> call(String requestId) =>
      _repository.offers(requestId);
}

class AcceptOfferUseCase {
  const AcceptOfferUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, String>> call(String offerId) =>
      _repository.accept(offerId);
}

class CancelRequestUseCase {
  const CancelRequestUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, Unit>> call(String requestId) =>
      _repository.cancel(requestId);
}

class GetOpenRequestsUseCase {
  const GetOpenRequestsUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, List<CustomRequest>>> call() => _repository.open();
}

/// A rider's price: the items and the delivery, neither negative.
class MakeOfferUseCase {
  const MakeOfferUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, Unit>> call({
    required String requestId,
    required int itemsInPiasters,
    required int deliveryInPiasters,
    String note = '',
  }) {
    if (itemsInPiasters < 0 || deliveryInPiasters <= 0) {
      return Future.value(
        const Left(ValidationFailure('Enter the delivery price.')),
      );
    }
    return _repository.offer(
      requestId: requestId,
      itemsInPiasters: itemsInPiasters,
      deliveryInPiasters: deliveryInPiasters,
      note: note.trim(),
    );
  }
}
