import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';
import 'package:hetta/features/support/domain/repositories/support_repository.dart';

class GetSupportContactsUseCase {
  const GetSupportContactsUseCase(this._repository);

  final SupportRepository _repository;

  Future<Either<Failure, SupportContacts>> call() => _repository.getContacts();
}
