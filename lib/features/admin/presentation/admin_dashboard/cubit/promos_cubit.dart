import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';

final class PromosCubit extends LoadCubit<List<PromoCode>> {
  PromosCubit({this.storeId});

  final AdminService _service = AdminService();
  final String? storeId;

  @override
  Future<List<PromoCode>> request() => _service.getPromos(storeId: storeId);

  Future<Failure?> save(PromoCode promo) async {
    try {
      await _service.savePromo(promo);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<Failure?> delete(String code) async {
    try {
      await _service.deletePromo(code);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}
