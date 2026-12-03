import 'package:flutter_map/flutter_map.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_map_marker.dart';
import 'package:hetta/core/widgets/app_map_tiles.dart';
import 'package:hetta/features/orders/domain/entities/tracking_map.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// A live map of the order: your door, the shop you chose and the rider.
/// The screen re-reads the order every few seconds, so the rider's pin moves.
class TrackingMapCard extends StatelessWidget {
  const TrackingMapCard({super.key, required this.map});

  final TrackingMap map;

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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            FlutterMap(
              // A new key when the points change, so the camera refits.
              key: ValueKey(map),
              options: _options(),
              children: [
                const AppMapTiles(),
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
                    if (map.rider case final GeoPoint p)
                      Marker(
                        point: _ll(p),
                        width: 44,
                        height: 44,
                        child: const AppMapMarker(
                          icon: AppIcons.delivery,
                          color: AppColors.success,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            PositionedDirectional(
              start: 12,
              top: 12,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: AppColors.surfaceCream,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    map.rider == null
                        ? l10n.trackingMapWaiting
                        : l10n.trackingMapLive,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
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
