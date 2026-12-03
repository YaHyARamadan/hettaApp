import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/usecases/admin_team_usecases.dart';

/// ViewModel for the admin's activity log.
final class AdminActivityCubit extends LoadCubit<List<ActivityEntry>> {
  AdminActivityCubit(this._getActivity);

  final GetActivityUseCase _getActivity;

  @override
  Future<Either<Failure, List<ActivityEntry>>> request() => _getActivity();
}
