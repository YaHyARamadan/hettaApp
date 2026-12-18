import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

final class AdminTeamCubit extends LoadCubit<List<TeamMember>> {
  AdminTeamCubit();

  final AdminService _service = AdminService();

  @override
  Future<List<TeamMember>> request() => _service.getTeam();

  Future<Failure?> create(NewStaffAccount account) async {
    try {
      await _service.createStaff(account);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<Failure?> setRole(String email, UserRole role) async {
    try {
      await _service.setRole(email, role);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}
