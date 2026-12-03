import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';

abstract interface class SupportRepository {
  Future<Either<Failure, SupportContacts>> getContacts();
}
