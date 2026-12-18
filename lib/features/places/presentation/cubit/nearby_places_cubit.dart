import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/places/data/places_service.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// ViewModel for the places near the customer on the home page.
final class NearbyPlacesCubit extends LoadCubit<List<NearbyPlace>> {
  NearbyPlacesCubit(this.from);

  final PlacesService _service = PlacesService();

  /// Where the customer is; null when unknown.
  final GeoPoint? from;

  @override
  Future<List<NearbyPlace>> request() => _service.getNearby(from: from);
}
