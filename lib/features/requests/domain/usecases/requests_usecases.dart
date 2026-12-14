import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/entities/request_draft.dart';
import 'package:hetta/features/requests/domain/repositories/requests_repository.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

class CreateRequestUseCase {
  const CreateRequestUseCase(this._repository);

  /// The shortest description riders can price.
  static const int minDescription = 3;

  final RequestsRepository _repository;

  /// Places the order once everything is there: the kind, a description,
  /// where from, where to and how the customer pays. Returns the order id.
  Future<Either<Failure, String>> call({
    required String description,
    required RequestKind? kind,
    required PickupPoint? pickup,
    required String? addressId,
    required String? paymentMethodId,
    String? placeId,
  }) {
    final String text = description.trim();
    if (text.length < minDescription ||
        kind == null ||
        pickup == null ||
        addressId == null ||
        paymentMethodId == null) {
      return Future.value(
        const Left(ValidationFailure('Describe it, pick where from and to.')),
      );
    }
    return _repository.create(
      RequestDraft(
        description: text,
        kind: kind,
        pickup: pickup,
        addressId: addressId,
        paymentMethodId: paymentMethodId,
        placeId: placeId,
      ),
    );
  }
}

/// "Order anything" explains itself once per device; the screen's info
/// button shows it again on demand.
class ShouldShowRequestIntroUseCase {
  const ShouldShowRequestIntroUseCase(this._repository);

  final RequestsRepository _repository;

  bool call() => !_repository.introSeen();
}

class MarkRequestIntroSeenUseCase {
  const MarkRequestIntroSeenUseCase(this._repository);

  final RequestsRepository _repository;

  Future<void> call() => _repository.markIntroSeen();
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

  /// The shortest transfer reference the server takes.
  static const int minReference = 4;

  final RequestsRepository _repository;

  /// A request paid by transfer needs the transfer's [paymentReference].
  Future<Either<Failure, String>> call(
    String offerId, {
    bool needsReference = false,
    String? paymentReference,
  }) {
    final String reference = paymentReference?.trim() ?? '';
    if (needsReference && reference.length < minReference) {
      return Future.value(
        const Left(ValidationFailure('Enter the transfer reference.')),
      );
    }
    return _repository.accept(
      offerId,
      paymentReference: reference.isEmpty ? null : reference,
    );
  }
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

/// A rider's price: what the items cost, and an optional raise on the
/// company's delivery fee (the customer sees it before accepting). The
/// delivery fee itself is set by the company from the distance.
class MakeOfferUseCase {
  const MakeOfferUseCase(this._repository);

  /// The largest raise a rider may add: 1,000 EGP.
  static const int maxExtraInPiasters = 100000;

  final RequestsRepository _repository;

  Future<Either<Failure, Unit>> call({
    required String requestId,
    required int itemsInPiasters,
    required int extraInPiasters,
    String note = '',
  }) {
    if (itemsInPiasters < 0 ||
        extraInPiasters < 0 ||
        extraInPiasters > maxExtraInPiasters) {
      return Future.value(
        const Left(ValidationFailure('Enter a valid price.')),
      );
    }
    return _repository.offer(
      requestId: requestId,
      itemsInPiasters: itemsInPiasters,
      extraInPiasters: extraInPiasters,
      note: note.trim(),
    );
  }
}
