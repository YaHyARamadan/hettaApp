import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/offers/data/datasources/offers_remote_datasource.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:hetta/features/offers/domain/repositories/offers_repository.dart';

final class OffersRepositoryImpl implements OffersRepository {
  const OffersRepositoryImpl(this._dataSource);

  final OffersRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, List<Offer>>> getOffers({
    required String languageCode,
  }) => guardRequest(() async {
    final models = await _dataSource.getOffers(languageCode: languageCode);
    return [for (final model in models) model.toEntity()];
  });
}
