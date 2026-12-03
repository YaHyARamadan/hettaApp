import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/features/admin/domain/usecases/admin_team_usecases.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

/// ViewModel for the admin's team tab.
final class AdminTeamCubit extends LoadCubit<List<TeamMember>> {
  AdminTeamCubit(this._getTeam, this._setRole, this._create);

  final GetTeamUseCase _getTeam;
  final SetRoleUseCase _setRole;
  final CreateStaffUseCase _create;

  @override
  Future<Either<Failure, List<TeamMember>>> request() => _getTeam();

  Future<Failure?> create(NewStaffAccount account) async {
    final result = await _create(account);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }

  Future<Failure?> setRole(String email, UserRole role) async {
    final result = await _setRole(email, role);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }
}
