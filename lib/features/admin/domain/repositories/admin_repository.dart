import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';

/// Everything an admin runs. The server checks the role on every call.
abstract interface class AdminRepository {
  Future<Either<Failure, List<StaffOrder>>> getOrders();

  Future<Either<Failure, Unit>> setOrderStatus(
    String orderId,
    OrderStatus status,
  );

  /// Hetta's catalog, or one store's products when [storeId] is given.
  Future<Either<Failure, List<ManagedProduct>>> getProducts({String? storeId});

  Future<Either<Failure, List<Category>>> getCategories(String languageCode);

  Future<Either<Failure, Unit>> saveProduct(ManagedProduct product);

  Future<Either<Failure, Unit>> deleteProduct(String productId);

  /// Uploads a catalog picture and returns its public URL. A restaurant's
  /// pictures go to its own folder ([storeId]).
  Future<Either<Failure, String>> uploadPicture(
    Uint8List bytes, {
    required String extension,
    String? storeId,
  });

  Future<Either<Failure, List<ManagedOffer>>> getOffers({String? storeId});

  Future<Either<Failure, Unit>> saveOffer(ManagedOffer offer);

  Future<Either<Failure, Unit>> deleteOffer(String offerId);

  Future<Either<Failure, List<TeamMember>>> getTeam();

  /// Promo codes: Hetta's, or one store's.
  Future<Either<Failure, List<PromoCode>>> getPromos({String? storeId});

  Future<Either<Failure, Unit>> savePromo(PromoCode promo);

  Future<Either<Failure, Unit>> deletePromo(String code);

  /// Opens the owner account of a partner store.
  Future<Either<Failure, Unit>> createStoreOwner(
    String storeId,
    NewStaffAccount account,
  );

  /// The latest changes to orders, newest first.
  Future<Either<Failure, List<ActivityEntry>>> getActivity();

  /// Opens a confirmed account for a staff member.
  Future<Either<Failure, Unit>> createStaff(NewStaffAccount account);

  /// Gives the account registered with [email] the [role].
  Future<Either<Failure, Unit>> setRole(String email, UserRole role);
}
