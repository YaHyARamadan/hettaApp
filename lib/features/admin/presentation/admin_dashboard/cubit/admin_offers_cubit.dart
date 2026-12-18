import 'dart:typed_data';

import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';

final class AdminOffersCubit extends LoadCubit<List<ManagedOffer>> {
  AdminOffersCubit({this.storeId});

  final AdminService _service = AdminService();
  final String? storeId;

  @override
  Future<List<ManagedOffer>> request() => _service.getOffers(storeId: storeId);

  Future<Failure?> save(ManagedOffer offer) async {
    try {
      await _service.saveOffer(offer);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<({String? url, Failure? failure})> uploadPicture(
    Uint8List bytes, {
    required String extension,
  }) async {
    try {
      final String url = await _service.uploadPicture(
        bytes,
        extension: extension,
        storeId: storeId,
      );
      return (url: url, failure: null);
    } catch (error) {
      return (url: null, failure: toFailure(error));
    }
  }

  Future<Failure?> delete(String offerId) async {
    try {
      await _service.deleteOffer(offerId);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}
