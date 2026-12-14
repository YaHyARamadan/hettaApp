import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/features/directions/domain/usecases/get_road_route_usecase.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// ViewModel for the route on the tracking map: the road from the rider
/// (through the shop, before pickup) to the customer's door. Null until
/// there are two stops; a straight line when no road route is found.
final class TrackingRouteCubit extends Cubit<RoadRoute?> {
  TrackingRouteCubit(this._getRoute) : super(null);

  final GetRoadRouteUseCase _getRoute;

  Future<void> follow(List<GeoPoint> stops) async {
    if (stops.length < 2) {
      emit(null);
      return;
    }
    final result = await _getRoute(stops);
    if (isClosed) return;
    emit(result.getOrElse((_) => RoadRoute.straight(stops)));
  }
}
