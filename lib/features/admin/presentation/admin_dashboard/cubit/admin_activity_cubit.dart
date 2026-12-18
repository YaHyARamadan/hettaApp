import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';

final class AdminActivityCubit extends LoadCubit<List<ActivityEntry>> {
  AdminActivityCubit();

  final AdminService _service = AdminService();

  @override
  Future<List<ActivityEntry>> request() => _service.getActivity();
}
