import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/requests/data/datasources/requests_remote_datasource.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/domain/entities/request_draft.dart';
import 'package:hetta/features/requests/domain/repositories/requests_repository.dart';

final class RequestsRepositoryImpl implements RequestsRepository {
  const RequestsRepositoryImpl(this._source, this._storage);

  final RequestsRemoteDataSource _source;
  final LocalStorage _storage;

  Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      guardRequest(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, String>> create(RequestDraft draft) =>
      guardRequest(() => _source.create(draft));

  @override
  Future<Either<Failure, List<CustomRequest>>> mine() =>
      guardRequest(_source.mine);

  @override
  Future<Either<Failure, List<RequestOffer>>> offers(String requestId) =>
      guardRequest(() => _source.offers(requestId));

  @override
  Future<Either<Failure, String>> accept(
    String offerId, {
    String? paymentReference,
  }) => guardRequest(() => _source.accept(offerId, paymentReference));

  @override
  Future<Either<Failure, Unit>> cancel(String requestId) =>
      _done(() => _source.cancel(requestId));

  @override
  Future<Either<Failure, List<CustomRequest>>> open() =>
      guardRequest(_source.open);

  @override
  bool introSeen() => _storage.getRequestIntroSeen();

  @override
  Future<void> markIntroSeen() => _storage.setRequestIntroSeen();

  @override
  Future<Either<Failure, Unit>> offer({
    required String requestId,
    required int itemsInPiasters,
    required int extraInPiasters,
    String note = '',
  }) => _done(
    () => _source.offer(requestId, itemsInPiasters, extraInPiasters, note),
  );
}
