import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';

/// ViewModel for the admin's offers tab.
final class AdminOffersCubit extends LoadCubit<List<ManagedOffer>> {
  AdminOffersCubit(
    this._getOffers,
    this._save,
    this._delete,
    this._upload, {
    this.storeId,
  });

  final String? storeId;

  final GetManagedOffersUseCase _getOffers;
  final SaveOfferUseCase _save;
  final DeleteOfferUseCase _delete;
  final UploadCatalogPictureUseCase _upload;

  @override
  Future<Either<Failure, List<ManagedOffer>>> request() =>
      _getOffers(storeId: storeId);

  Future<Failure?> save(ManagedOffer offer) async {
    final result = await _save(offer);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }

  /// Uploads an offer picture (into the restaurant's folder for a store) and
  /// returns its URL.
  Future<Either<Failure, String>> uploadPicture(
    Uint8List bytes, {
    required String extension,
  }) => _upload(bytes, extension: extension, storeId: storeId);

  Future<Failure?> delete(String offerId) async {
    final result = await _delete(offerId);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
