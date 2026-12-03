import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';

/// ViewModel for promo codes: Hetta's (admin) or one store's (its owner).
final class PromosCubit extends LoadCubit<List<PromoCode>> {
  PromosCubit(this._get, this._save, this._delete, {this.storeId});

  final GetPromosUseCase _get;
  final SavePromoUseCase _save;
  final DeletePromoUseCase _delete;
  final String? storeId;

  @override
  Future<Either<Failure, List<PromoCode>>> request() => _get(storeId: storeId);

  Future<Failure?> save(PromoCode promo) async {
    final result = await _save(promo);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }

  Future<Failure?> delete(String code) async {
    final result = await _delete(code);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
