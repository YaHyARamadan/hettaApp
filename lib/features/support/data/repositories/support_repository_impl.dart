import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/support/data/datasources/support_remote_datasource.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';
import 'package:hetta/features/support/domain/repositories/support_repository.dart';

final class SupportRepositoryImpl implements SupportRepository {
  const SupportRepositoryImpl(this._dataSource);

  final SupportRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, SupportContacts>> getContacts() =>
      guardRequest(_dataSource.getContacts);
}
