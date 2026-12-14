import 'package:flutter_map/flutter_map.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/rider_glide_layer.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_map_status_chip.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_map_marker.dart';
import 'package:hetta/core/widgets/app_map_tiles.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/features/orders/domain/entities/tracking_map.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// A live map of the order: your door, the shop you chose and the rider.
/// The screen re-reads the order every few seconds, so the rider's pin moves.
class TrackingMapCard extends StatelessWidget {
  const TrackingMapCard({super.key, required this.map, this.route});

  final TrackingMap map;

  /// The road to follow, drawn under the pins; null while it loads.
  final RoadRoute? route;

  static LatLng _ll(GeoPoint p) => LatLng(p.latitude, p.longitude);

  MapOptions _options() {
    final List<LatLng> points = [for (final p in map.points) _ll(p)];
    if (points.length == 1) {
      return MapOptions(
        initialCenter: points.single,
        initialZoom: 15,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
        ),
      );
    }
    return MapOptions(
      initialCameraFit: CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(48),
        maxZoom: 16,
      ),
      interactionOptions: const InteractionOptions(
        flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            FlutterMap(
              // A new key only when the fixed points change, so the camera
              // refits for a new trip but the moving rider never resets it.
              key: ValueKey((map.destination, map.pickup)),
              options: _options(),
              children: [
                const AppMapTiles(),
                if (route case final RoadRoute r when r.path.length > 1)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [for (final p in r.path) _ll(p)],
                        strokeWidth: 6,
                        color: AppColors.ink700,
                        borderStrokeWidth: 2,
                        borderColor: AppColors.primary,
                        pattern: r.followsRoads
                            ? const StrokePattern.solid()
                            : StrokePattern.dashed(segments: const [12, 8]),
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    if (map.destination case final GeoPoint p)
                      Marker(
                        point: _ll(p),
                        width: 40,
                        height: 40,
                        child: const AppMapMarker(icon: AppIcons.home),
                      ),
                    if (map.pickup case final GeoPoint p)
                      Marker(
                        point: _ll(p),
                        width: 40,
                        height: 40,
                        child: const AppMapMarker(
                          icon: AppIcons.storefront,
                          color: AppColors.accent,
                        ),
                      ),
                  ],
                ),
                if (map.rider case final GeoPoint p)
                  RiderGlideLayer(point: _ll(p)),
              ],
            ),
            PositionedDirectional(
              start: 12,
              top: 12,
              child: TrackingMapStatusChip(
                live: map.rider != null,
                route: route,
              ),
            ),
            PositionedDirectional(
              end: 8,
              bottom: 4,
              child: Text(
                AppMapTiles.attribution,
                style: AppTextStyles.caption.copyWith(fontSize: 9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
