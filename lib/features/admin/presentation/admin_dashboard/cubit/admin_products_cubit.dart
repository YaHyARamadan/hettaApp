import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';

final class AdminProductsCubit extends LoadCubit<List<ManagedProduct>> {
  AdminProductsCubit({this.storeId});

  final AdminService _service = AdminService();
  final String? storeId;

  @override
  Future<List<ManagedProduct>> request() =>
      _service.getProducts(storeId: storeId);

  Future<Failure?> delete(String productId) async {
    try {
      await _service.deleteProduct(productId);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}
