import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

class GetTeamUseCase {
  const GetTeamUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<TeamMember>>> call() => _repository.getTeam();
}

/// Checks the form, then opens the account.
class CreateStaffUseCase {
  const CreateStaffUseCase(this._repository);

  final AdminRepository _repository;

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<Either<Failure, Unit>> call(NewStaffAccount account) {
    if (account.name.trim().isEmpty ||
        !_email.hasMatch(account.email.trim()) ||
        account.password.length < 6 ||
        account.role == UserRole.customer) {
      return Future.value(
        const Left(ValidationFailure('Name, email and a 6+ password.')),
      );
    }
    return _repository.createStaff(account);
  }
}

class SetRoleUseCase {
  const SetRoleUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(String email, UserRole role) {
    final String clean = email.trim().toLowerCase();
    if (!clean.contains('@')) {
      return Future.value(const Left(ValidationFailure('Enter an email.')));
    }
    return _repository.setRole(clean, role);
  }
}

class GetActivityUseCase {
  const GetActivityUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<ActivityEntry>>> call() =>
      _repository.getActivity();
}

class CreateStoreOwnerUseCase {
  const CreateStoreOwnerUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(String storeId, NewStaffAccount account) {
    if (account.name.trim().isEmpty ||
        !account.email.contains('@') ||
        account.password.length < 6) {
      return Future.value(
        const Left(ValidationFailure('Name, email and a 6+ password.')),
      );
    }
    return _repository.createStoreOwner(storeId, account);
  }
}
