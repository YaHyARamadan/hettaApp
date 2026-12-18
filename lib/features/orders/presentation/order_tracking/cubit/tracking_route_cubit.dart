import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/directions/data/directions_service.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// ViewModel for the route on the tracking map: the road from the rider
/// (through the shop, before pickup) to the customer's door.
final class TrackingRouteCubit extends Cubit<RoadRoute?> {
  TrackingRouteCubit() : super(null);

  Future<void> follow(List<GeoPoint> stops) async {
    if (stops.length < 2) {
      emit(null);
      return;
    }
    try {
      final RoadRoute route = await DirectionsService.instance.route(stops);
      if (isClosed) return;
      emit(route);
    } catch (_) {
      if (isClosed) return;
      emit(RoadRoute.straight(stops));
    }
  }
}
