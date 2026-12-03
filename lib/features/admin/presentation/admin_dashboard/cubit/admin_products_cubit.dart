import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';

/// ViewModel for the admin's products tab.
final class AdminProductsCubit extends LoadCubit<List<ManagedProduct>> {
  AdminProductsCubit(this._getProducts, this._delete, {this.storeId});

  /// Set for a store's dashboard; null for Hetta's own catalog.
  final String? storeId;

  final GetManagedProductsUseCase _getProducts;
  final DeleteProductUseCase _delete;

  @override
  Future<Either<Failure, List<ManagedProduct>>> request() =>
      _getProducts(storeId: storeId);

  Future<Failure?> delete(String productId) async {
    final result = await _delete(productId);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
