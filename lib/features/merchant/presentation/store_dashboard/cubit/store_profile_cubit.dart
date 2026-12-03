import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/places/places.dart';

final class StoreProfileCubit extends LoadCubit<PartnerPlace> {
  StoreProfileCubit(this._get, this._save, this.storeId);

  final GetPlaceUseCase _get;
  final SavePlaceUseCase _save;
  final String storeId;

  @override
  Future<Either<Failure, PartnerPlace>> request() => _get(storeId);

  Future<Failure?> save(PartnerPlace store) async {
    final result = await _save(store);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }
}
