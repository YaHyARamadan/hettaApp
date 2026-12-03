import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/requests/data/datasources/requests_remote_datasource.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/repositories/requests_repository.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';

final class RequestsRepositoryImpl implements RequestsRepository {
  const RequestsRepositoryImpl(this._source);

  final RequestsRemoteDataSource _source;

  Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      guardRequest(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> create({
    required String description,
    required PickupPoint pickup,
    required String addressId,
    String? placeId,
  }) => _done(() => _source.create(description, pickup, addressId, placeId));

  @override
  Future<Either<Failure, List<CustomRequest>>> mine() =>
      guardRequest(_source.mine);

  @override
  Future<Either<Failure, List<RequestOffer>>> offers(String requestId) =>
      guardRequest(() => _source.offers(requestId));

  @override
  Future<Either<Failure, String>> accept(String offerId) =>
      guardRequest(() => _source.accept(offerId));

  @override
  Future<Either<Failure, Unit>> cancel(String requestId) =>
      _done(() => _source.cancel(requestId));

  @override
  Future<Either<Failure, List<CustomRequest>>> open() =>
      guardRequest(_source.open);

  @override
  Future<Either<Failure, Unit>> offer({
    required String requestId,
    required int itemsInPiasters,
    required int deliveryInPiasters,
    String note = '',
  }) => _done(
    () => _source.offer(requestId, itemsInPiasters, deliveryInPiasters, note),
  );
}
