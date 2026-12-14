import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/places/domain/entities/nearby_place.dart';
import 'package:hetta/features/places/domain/usecases/places_usecases.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// ViewModel for the places near the customer on the home page.
final class NearbyPlacesCubit extends LoadCubit<List<NearbyPlace>> {
  NearbyPlacesCubit(this._getNearby, this.from);

  final GetNearbyPlacesUseCase _getNearby;

  /// Where the customer is; null when unknown.
  final GeoPoint? from;

  @override
  Future<Either<Failure, List<NearbyPlace>>> request() =>
      _getNearby(from: from);
}
