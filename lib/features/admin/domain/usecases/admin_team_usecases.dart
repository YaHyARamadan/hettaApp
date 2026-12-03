import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

class GetTeamUseCase {
  const GetTeamUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<TeamMember>>> call() => _repository.getTeam();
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
