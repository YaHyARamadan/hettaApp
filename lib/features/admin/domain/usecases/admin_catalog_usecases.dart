import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/shared/domain/entities/category.dart';

class GetManagedProductsUseCase {
  const GetManagedProductsUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<ManagedProduct>>> call({String? storeId}) =>
      _repository.getProducts(storeId: storeId);
}

class GetAdminCategoriesUseCase {
  const GetAdminCategoriesUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<Category>>> call(String languageCode) =>
      _repository.getCategories(languageCode);
}

/// Checks the product, then saves it.
class SaveProductUseCase {
  const SaveProductUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(ManagedProduct product) {
    if (product.nameEn.trim().isEmpty ||
        product.nameAr.trim().isEmpty ||
        product.categoryId.isEmpty ||
        product.priceInPiasters <= 0) {
      return Future.value(
        const Left(ValidationFailure('Name, category and price are required.')),
      );
    }
    return _repository.saveProduct(product);
  }
}

class DeleteProductUseCase {
  const DeleteProductUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(String productId) =>
      _repository.deleteProduct(productId);
}

class UploadCatalogPictureUseCase {
  const UploadCatalogPictureUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, String>> call(
    Uint8List bytes, {
    required String extension,
    String? storeId,
  }) =>
      _repository.uploadPicture(bytes, extension: extension, storeId: storeId);
}

class GetManagedOffersUseCase {
  const GetManagedOffersUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<ManagedOffer>>> call({String? storeId}) =>
      _repository.getOffers(storeId: storeId);
}

/// Checks the offer, then saves it.
class SaveOfferUseCase {
  const SaveOfferUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(ManagedOffer offer) {
    if (offer.titleEn.trim().isEmpty || offer.titleAr.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('A title is required in both languages.')),
      );
    }
    return _repository.saveOffer(offer);
  }
}

class DeleteOfferUseCase {
  const DeleteOfferUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(String offerId) =>
      _repository.deleteOffer(offerId);
}

class GetPromosUseCase {
  const GetPromosUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<PromoCode>>> call({String? storeId}) =>
      _repository.getPromos(storeId: storeId);
}

/// A code of 3-20 letters or digits and a percent from 1 to 100.
class SavePromoUseCase {
  const SavePromoUseCase(this._repository);

  final AdminRepository _repository;

  static final RegExp _code = RegExp(r'^[A-Z0-9]{3,20}$');

  Future<Either<Failure, Unit>> call(PromoCode promo) {
    if (!_code.hasMatch(promo.code) ||
        promo.percentOff < 1 ||
        promo.percentOff > 100) {
      return Future.value(const Left(ValidationFailure('Invalid promo code.')));
    }
    return _repository.savePromo(promo);
  }
}

class DeletePromoUseCase {
  const DeletePromoUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(String code) =>
      _repository.deletePromo(code);
}
