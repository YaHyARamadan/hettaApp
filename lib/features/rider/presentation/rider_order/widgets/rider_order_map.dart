import 'package:flutter_map/flutter_map.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_map_marker.dart';
import 'package:hetta/core/widgets/app_map_tiles.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// The trip on a map: where the rider is, the pickup and the customer's
/// door, with a dashed line from pickup to door. Nothing without points.
class RiderOrderMap extends StatelessWidget {
  const RiderOrderMap({super.key, required this.order, this.here});

  final StaffOrder order;

  /// Where the rider is, when known.
  final GeoPoint? here;

  static LatLng _ll(GeoPoint p) => LatLng(p.latitude, p.longitude);

  static const InteractionOptions _gestures = InteractionOptions(
    flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
  );

  @override
  Widget build(BuildContext context) {
    final GeoPoint? pickup = order.pickupPoint;
    final GeoPoint? drop = order.dropPoint;
    final GeoPoint? rider = here;
    final List<LatLng> points = [
      for (final GeoPoint? p in [pickup, drop, rider])
        if (p != null) _ll(p),
    ];
    if (points.isEmpty) return const SizedBox.shrink();
    final MapOptions options = points.length == 1
        ? MapOptions(
            initialCenter: points.single,
            initialZoom: 15,
            interactionOptions: _gestures,
          )
        : MapOptions(
            initialCameraFit: CameraFit.coordinates(
              coordinates: points,
              padding: const EdgeInsets.all(48),
              maxZoom: 16,
            ),
            interactionOptions: _gestures,
          );
    Marker pin(GeoPoint p, Widget child) =>
        Marker(point: _ll(p), width: 40, height: 40, child: child);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 240,
        child: Stack(
          children: [
            FlutterMap(
              key: ValueKey((pickup, drop)),
              options: options,
              children: [
                const AppMapTiles(),
                if (pickup != null && drop != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_ll(pickup), _ll(drop)],
                        strokeWidth: 4,
                        color: AppColors.inkSolid,
                        pattern: StrokePattern.dashed(segments: const [12, 8]),
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    if (drop != null)
                      pin(drop, const AppMapMarker(icon: AppIcons.home)),
                    if (pickup != null)
                      pin(
                        pickup,
                        const AppMapMarker(
                          icon: AppIcons.storefront,
                          color: AppColors.accent,
                        ),
                      ),
                    if (rider != null)
                      pin(
                        rider,
                        const AppMapMarker(
                          icon: AppIcons.delivery,
                          color: AppColors.info,
                        ),
                      ),
                  ],
                ),
              ],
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
