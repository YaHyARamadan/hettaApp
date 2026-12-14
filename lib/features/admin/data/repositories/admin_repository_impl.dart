import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/admin/data/datasources/admin_remote_datasource.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

final class AdminRepositoryImpl implements AdminRepository {
  const AdminRepositoryImpl(this._source);

  final AdminRemoteDataSource _source;

  Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      guardRequest(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, List<StaffOrder>>> getOrders() =>
      guardRequest(_source.getOrders);

  @override
  Future<Either<Failure, Unit>> setOrderStatus(
    String orderId,
    OrderStatus status,
  ) => _done(() => _source.setOrderStatus(orderId, status));

  @override
  Future<Either<Failure, List<ManagedProduct>>> getProducts({
    String? storeId,
  }) => guardRequest(() => _source.getProducts(storeId: storeId));

  @override
  Future<Either<Failure, List<Category>>> getCategories(String languageCode) =>
      guardRequest(() => _source.getCategories(languageCode));

  @override
  Future<Either<Failure, Unit>> saveProduct(ManagedProduct product) =>
      _done(() => _source.saveProduct(product));

  @override
  Future<Either<Failure, Unit>> deleteProduct(String productId) =>
      _done(() => _source.deleteProduct(productId));

  @override
  Future<Either<Failure, String>> uploadPicture(
    Uint8List bytes, {
    required String extension,
    String? storeId,
  }) => guardRequest(
    () => _source.uploadPicture(bytes, extension: extension, storeId: storeId),
  );

  @override
  Future<Either<Failure, List<ManagedOffer>>> getOffers({String? storeId}) =>
      guardRequest(() => _source.getOffers(storeId: storeId));

  @override
  Future<Either<Failure, List<PromoCode>>> getPromos({String? storeId}) =>
      guardRequest(() => _source.getPromos(storeId: storeId));

  @override
  Future<Either<Failure, Unit>> savePromo(PromoCode promo) =>
      _done(() => _source.savePromo(promo));

  @override
  Future<Either<Failure, Unit>> deletePromo(String code) =>
      _done(() => _source.deletePromo(code));

  @override
  Future<Either<Failure, Unit>> createStoreOwner(
    String storeId,
    NewStaffAccount account,
  ) => _done(() => _source.createStoreOwner(storeId, account));

  @override
  Future<Either<Failure, Unit>> saveOffer(ManagedOffer offer) =>
      _done(() => _source.saveOffer(offer));

  @override
  Future<Either<Failure, Unit>> deleteOffer(String offerId) =>
      _done(() => _source.deleteOffer(offerId));

  @override
  Future<Either<Failure, List<TeamMember>>> getTeam() =>
      guardRequest(_source.getTeam);

  @override
  Future<Either<Failure, List<ActivityEntry>>> getActivity() =>
      guardRequest(_source.getActivity);

  @override
  Future<Either<Failure, Unit>> createStaff(NewStaffAccount account) =>
      _done(() => _source.createStaff(account));

  @override
  Future<Either<Failure, Unit>> setRole(String email, UserRole role) =>
      _done(() => _source.setRole(email, role));
}
