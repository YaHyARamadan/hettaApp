import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/admin.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';

/// A store's work. The server checks membership on every call.
abstract interface class MerchantRepository {
  Future<Either<Failure, List<MyStore>>> myStores();

  Future<Either<Failure, List<StoreOrder>>> orders(String storeId);

  /// Accept (start preparing) or reject a new order.
  Future<Either<Failure, Unit>> answer(String orderId, {required bool accept});

  Future<Either<Failure, List<StoreMember>>> team(String storeId);

  Future<Either<Failure, Unit>> addStaff(
    String storeId,
    NewStaffAccount account,
  );

  Future<Either<Failure, Unit>> removeStaff(String storeId, String userId);
}
