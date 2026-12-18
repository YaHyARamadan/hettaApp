import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/places/data/places_service.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';

/// ViewModel for a list of partner places (one category, or all for admins),
/// with save and delete for the admin.
final class PlacesCubit extends LoadCubit<List<PartnerPlace>> {
  PlacesCubit({this.categoryId});

  final PlacesService _service = PlacesService();
  final String? categoryId;

  @override
  Future<List<PartnerPlace>> request() =>
      _service.list(categoryId: categoryId);

  Future<Failure?> save(PartnerPlace place) async {
    try {
      await _service.save(place);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  Future<Failure?> delete(String placeId) async {
    try {
      await _service.delete(placeId);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}
