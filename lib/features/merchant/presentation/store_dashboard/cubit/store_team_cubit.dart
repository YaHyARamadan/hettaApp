import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/admin.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/domain/usecases/merchant_usecases.dart';

final class StoreTeamCubit extends LoadCubit<List<StoreMember>> {
  StoreTeamCubit(this._get, this._add, this._remove, this.storeId);

  final GetStoreTeamUseCase _get;
  final AddStoreStaffUseCase _add;
  final RemoveStoreStaffUseCase _remove;
  final String storeId;

  @override
  Future<Either<Failure, List<StoreMember>>> request() => _get(storeId);

  Future<Failure?> add(NewStaffAccount account) async {
    final result = await _add(storeId, account);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }

  Future<Failure?> remove(String userId) async {
    final result = await _remove(storeId, userId);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
