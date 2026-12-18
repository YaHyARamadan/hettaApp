import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/merchant/data/merchant_service.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';

final class StoreTeamCubit extends LoadCubit<List<StoreMember>> {
  StoreTeamCubit(this.storeId);

  final MerchantService _service = MerchantService();
  final String storeId;

  @override
  Future<List<StoreMember>> request() => _service.team(storeId);

  Future<Failure?> add(NewStaffAccount account) async {
    try {
      await _service.addStaff(storeId, account);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<Failure?> remove(String userId) async {
    try {
      await _service.removeStaff(storeId, userId);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}
