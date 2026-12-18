import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/places/data/places_service.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';

final class StoreProfileCubit extends LoadCubit<PartnerPlace> {
  StoreProfileCubit(this.storeId);

  final PlacesService _places = PlacesService();
  final String storeId;

  @override
  Future<PartnerPlace> request() => _places.byId(storeId);

  Future<Failure?> save(PartnerPlace store) async {
    try {
      await _places.save(store);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}
